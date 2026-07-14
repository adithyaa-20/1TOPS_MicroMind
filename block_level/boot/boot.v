module boot_rom #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 10, // 2^10 = 1024 words = 4 KB
    parameter ROM_INIT_FILE = "bootloader.hex",
    parameter ADDR_DECODE_CHECK = 0
)(
    input wire clk,
    input wire rst_n,
    // Read Address Channel
    input wire [31:0] s_axi_araddr,
    input wire [2:0] s_axi_arprot,
    input wire s_axi_arvalid,
    output reg s_axi_arready,
    // Read Data Channel
    output reg [DATA_WIDTH-1:0] s_axi_rdata,
    output reg [1:0] s_axi_rresp,
    output reg s_axi_rvalid,
    input wire s_axi_rready,
    // Write Address Channel
    input wire [31:0] s_axi_awaddr,
    input wire [2:0] s_axi_awprot,
    input wire s_axi_awvalid,
    output reg s_axi_awready,
    // Write Data Channel
    input wire [DATA_WIDTH-1:0] s_axi_wdata,
    input wire [3:0] s_axi_wstrb,
    input wire s_axi_wvalid, output reg s_axi_wready,
    // Write Response Channel
    output reg [1:0] s_axi_bresp,
    output reg s_axi_bvalid,
    input wire s_axi_bready
);
    initial begin
        if (ADDR_WIDTH < 1 || ADDR_WIDTH > 27) begin
            $error("boot_rom: ADDR_WIDTH=%0d out of supported range [1..27]", ADDR_WIDTH);
            $finish;
        end
    end
    // ROM storage
    reg [DATA_WIDTH-1:0] mem [0:(2**ADDR_WIDTH)-1];
    initial begin
        $readmemh(ROM_INIT_FILE, mem, 0, (2**ADDR_WIDTH)-1);
    end
    reg aw_done;
    reg w_done;
    wire aw_accept = s_axi_awvalid && !s_axi_awready && !aw_done && !s_axi_bvalid;
    wire w_accept = s_axi_wvalid && !s_axi_wready && !w_done && !s_axi_bvalid;
    // Read pipeline — unified always-block (R4, R5)
    reg [ADDR_WIDTH-1:0] rd_addr_lat;
    reg [ADDR_WIDTH-1:0] rd_addr_pend;
    reg rd_oob_lat;
    reg rd_oob_pend; reg rd_pending;
    reg ar_seen; // suppresses re-accepting a lingering ARVALID as a new request
    // Combinational OOB: high bits above the ROM window must be zero.
    wire rd_oob = (|s_axi_araddr[31:ADDR_WIDTH+2]);

    // ---- Race-fix helper signals -------------------------------------
    // A new AR is being accepted this cycle (same qualifying condition
    // the original accept logic used).
    wire accepting = s_axi_arvalid && !s_axi_arready && !ar_seen;
    // The current response handshake completes this cycle.
    wire retiring  = s_axi_rvalid && s_axi_rready;
    // Will the ACTIVE slot be free for a new occupant this cycle? Either
    // it's already idle, or it's being vacated by "retiring" right now
    // AND there's nothing queued in "pending" to promote into it.
    // NOTE: this must be shared, identically, by both the AR-accept
    // logic and the R-retire logic below. In the original code each
    // block independently re-derived this from the same pre-edge
    // rd_pending/s_axi_rvalid values but drew *different* conclusions
    // about what the other block was doing this same cycle — that
    // mismatch is what produced the illegal {rvalid=0, rd_pending=1}
    // bin (FCIBH) when a new AR arrived in the same cycle an
    // unpending response was retired.
    wire active_will_be_free = !s_axi_rvalid ||
                                (s_axi_rvalid && s_axi_rready && !rd_pending);
    // -------------------------------------------------------------------

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s_axi_arready <= 1'b0;
            s_axi_rvalid <= 1'b0;
            s_axi_rdata <= {DATA_WIDTH{1'b0}};
            s_axi_rresp <= 2'b00;
            rd_addr_lat <= {ADDR_WIDTH{1'b0}};
            rd_addr_pend <= {ADDR_WIDTH{1'b0}};
            rd_oob_lat <= 1'b0;
            rd_oob_pend <= 1'b0;
            rd_pending <= 1'b0;
            ar_seen <= 1'b0;
        end else begin
            s_axi_arready <= 1'b0;
            if (!s_axi_arvalid) begin
                ar_seen <= 1'b0;
            end
            // Priority: active slot first, then pending slot.
            if (accepting) begin
                if (active_will_be_free) begin
                    // Active slot free now, OR being vacated this very
                    // cycle with nothing pending to promote — route
                    // straight into active (bypassing pending) so the
                    // pending-side bookkeeping never sees a spurious
                    // "pending set with no active" state.
                    s_axi_arready <= 1'b1;
                    ar_seen <= 1'b1;
                    rd_addr_lat <= s_axi_araddr[2 +: ADDR_WIDTH];
                    rd_oob_lat <= rd_oob; // latch alongside address (R5)
                end else if (!rd_pending) begin
                    // Active slot busy and staying busy, pending slot free — buffer
                    s_axi_arready <= 1'b1;
                    ar_seen <= 1'b1;
                    rd_addr_pend <= s_axi_araddr[2 +: ADDR_WIDTH];
                    rd_oob_pend <= rd_oob; // latch alongside address (R5)
                    rd_pending <= 1'b1;
                end
                // else: both slots occupied — back-pressure (ARREADY stays 0)
            end
            // ---- Read data / response ----
            if (s_axi_arready && s_axi_arvalid && !s_axi_rvalid) begin
                // Delayed load: address was latched into rd_addr_lat on a
                // prior cycle (active slot was idle when accepted).
                s_axi_rvalid <= 1'b1;
                s_axi_rdata <= mem[rd_addr_lat];
                s_axi_rresp <= (ADDR_DECODE_CHECK && rd_oob_lat) ? 2'b10 : 2'b00;
            end else if (retiring) begin
                // Master accepted current response.
                if (rd_pending) begin
                    s_axi_rvalid <= 1'b1;
                    s_axi_rdata <= mem[rd_addr_pend];
                    s_axi_rresp <= (ADDR_DECODE_CHECK && rd_oob_pend) ? 2'b10 : 2'b00;
                    rd_addr_lat <= rd_addr_pend;
                    rd_oob_lat <= rd_oob_pend;
                    rd_pending <= 1'b0;
                end else if (accepting && active_will_be_free) begin
                    // FIX: a new AR is landing in the active slot in the
                    // exact same cycle the outgoing response is retired
                    // and nothing was pending. Load it immediately
                    // instead of dropping rvalid to 0 — dropping it here
                    // is what previously stranded the newly-accepted
                    // request (rd_pending would go high next cycle with
                    // rvalid low and no logic left to promote it).
                    s_axi_rvalid <= 1'b1;
                    s_axi_rdata <= mem[s_axi_araddr[2 +: ADDR_WIDTH]];
                    s_axi_rresp <= (ADDR_DECODE_CHECK && rd_oob) ? 2'b10 : 2'b00;
                end else begin
                    s_axi_rvalid <= 1'b0;
                end
            end
        end
    end // Read channels

    // Write channels
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s_axi_awready <= 1'b0;
            s_axi_wready <= 1'b0;
            s_axi_bvalid <= 1'b0;
            s_axi_bresp <= 2'b10; // SLVERR held at reset (R3)
            aw_done <= 1'b0;
            w_done <= 1'b0;
        end else begin
            // --- Write Address Channel ---
            if (aw_accept) begin
                s_axi_awready <= 1'b1;
                aw_done <= 1'b1;
            end else begin
                s_axi_awready <= 1'b0;
            end
            // --- Write Data Channel ---
            if (w_accept) begin
                s_axi_wready <= 1'b1;
                w_done <= 1'b1;
            end else begin
                s_axi_wready <= 1'b0;
            end
            // --- Write Response Channel ---
            if ((aw_done || aw_accept) &&
                (w_done || w_accept) && !s_axi_bvalid) begin
                s_axi_bvalid <= 1'b1;
                s_axi_bresp <= 2'b10; // SLVERR — ROM is not writable
                aw_done <= 1'b0;
                w_done <= 1'b0;
            end else if (s_axi_bvalid && s_axi_bready) begin
                s_axi_bvalid <= 1'b0;
            end
        end
    end
endmodule
