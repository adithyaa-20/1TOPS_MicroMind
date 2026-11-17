`include "header.vh"

module DataBus_AXI4Lite #(
    parameter integer ADDR_WIDTH  = 32,
    parameter integer DATA_WIDTH  = 32,
    parameter integer STATE_WIDTH = 3
)(
    input  wire                    clk,
    input  wire                    rst_n,

    // ---------------- CPU interface ----------------
    input  wire                    mem_r,
    input  wire                    mem_wr,
    input  wire [2:0]              funct3,       // load/store type (LB/LH/LW/...)

    input  wire [ADDR_WIDTH-1:0]   alu_result,   // access address
    input  wire [DATA_WIDTH-1:0]   rd2,          // store data

    output reg  [DATA_WIDTH-1:0]   load_data,

    output wire                    stall_d,

    output reg                     load_fault,   // 1-cycle pulse on read error
    output reg                     store_fault,  // 1-cycle pulse on write error

    output wire                    misalign_load,
    output wire                    misalign_store,

    // ---------------- AXI4-Lite read address ----------------
    output reg  [ADDR_WIDTH-1:0]   axi_araddr,
    output reg                     axi_arvalid,
    input  wire                    axi_arready,

    // ---------------- AXI4-Lite read data ----------------
    input  wire [DATA_WIDTH-1:0]   axi_rdata,
    input  wire [1:0]              axi_rresp,
    input  wire                    axi_rvalid,
    output wire                    axi_rready,

    // ---------------- AXI4-Lite write address ----------------
    output reg  [ADDR_WIDTH-1:0]   axi_awaddr,
    output reg                     axi_awvalid,
    input  wire                    axi_awready,

    // ---------------- AXI4-Lite write data ----------------
    output reg [DATA_WIDTH-1:0]    axi_wdata,
    output reg [(DATA_WIDTH/8)-1:0] axi_wstrb,
    output reg                     axi_wvalid,
    input  wire                    axi_wready,

    // ---------------- AXI4-Lite write response ----------------
    input  wire [1:0]              axi_bresp,
    input  wire                    axi_bvalid,
    output wire                    axi_bready
);

// ---------------- FSM states ----------------
localparam [STATE_WIDTH-1:0] IDLE       = 3'd0;
localparam [STATE_WIDTH-1:0] READ_ADDR  = 3'd1;
localparam [STATE_WIDTH-1:0] READ_DATA  = 3'd2;
localparam [STATE_WIDTH-1:0] WRITE_REQ  = 3'd3;
localparam [STATE_WIDTH-1:0] WRITE_RESP = 3'd4;
localparam [STATE_WIDTH-1:0] FAULT      = 3'd5;  // misaligned access, no AXI traffic

reg [STATE_WIDTH-1:0] state;

// Access size: 00 = byte, 01 = half, 10 = word (enough for stores)
wire [1:0] mem_size = funct3[1:0];

// ---------------- Internal registers ----------------

// Write handshake done flags
reg aw_hs_done;
reg w_hs_done;

// Load info latched at request time (stays valid during the multi-cycle read)
reg [2:0] load_funct3_r;
reg [1:0] load_byte_addr;

// ---------------- AXI ready signals ----------------
assign axi_rready = (state == READ_DATA);
assign axi_bready = (state == WRITE_RESP);

// ---------------- Pipeline stall ----------------
// load_data is written on the same edge the handshake completes,
// so it is only valid one cycle later.
// just_completed is a 1-cycle pulse for exactly that cycle:
//   - state is already IDLE, but mem_r/mem_wr are still high (stale)
//   - the pulse lets stall_d drop so the pipeline advances with valid load_data
// Keep the pulse to ONE cycle. A longer window lets a new load/store
// in IE get skipped (never sent, never stalled).

// Debug canary: shows which file version got compiled
initial $display("CANARY_DATABUS_V8 file=%m compiled_at_%0t", $time);

reg just_completed;
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        just_completed <= 1'b0;
    end else begin
        just_completed <= (state == READ_DATA  && axi_rvalid && axi_rready) ||
                          (state == WRITE_RESP && axi_bvalid && axi_bready);
    end
end

assign stall_d = (state != IDLE) ||
                 ((mem_r || mem_wr) && !just_completed);

// ---------------- Write handshake look-ahead ----------------
// Lets the FSM move on when AW and W complete on the same edge
wire aw_done_now = aw_hs_done || (axi_awvalid && axi_awready);
wire w_done_now  = w_hs_done  || (axi_wvalid  && axi_wready);

// ---------------- Misalignment check ----------------
// Word must be 4-byte aligned, half must be 2-byte aligned, byte is always ok.
// Checked before any AXI request, so a misaligned access never reaches the bus.
wire misaligned = (mem_size[1]        && (alu_result[1:0] != 2'b00)) ||
                  ((mem_size == `MEM_SIZE_HALF) && alu_result[0]);

assign misalign_load  = mem_r  && misaligned;
assign misalign_store = mem_wr && misaligned;

// ---------------- Store byte lanes (WSTRB) and write data ----------------
// Assumes DATA_WIDTH = 32
reg [(DATA_WIDTH/8)-1:0] wstrb_gen;
reg [DATA_WIDTH-1:0]     wdata_gen;

always @*
begin
    case(mem_size)

        `MEM_SIZE_BYTE:
        begin
            case(alu_result[1:0])
                2'b00:   wstrb_gen = `WSTRB_BYTE0;
                2'b01:   wstrb_gen = `WSTRB_BYTE1;
                2'b10:   wstrb_gen = `WSTRB_BYTE2;
                default: wstrb_gen = `WSTRB_BYTE3;
            endcase
            wdata_gen = {4{rd2[7:0]}};      // repeat byte on all lanes
        end

        `MEM_SIZE_HALF:
        begin
            case(alu_result[1])
                1'b0:    wstrb_gen = `WSTRB_HALF_LOW;
                default: wstrb_gen = `WSTRB_HALF_HIGH;
            endcase
            wdata_gen = {2{rd2[15:0]}};     // repeat half on both lanes
        end

        default: // word
        begin
            wstrb_gen = {(DATA_WIDTH/8){1'b1}};
            wdata_gen = rd2;
        end

    endcase
end

// ---------------- Load data extraction ----------------
// funct3: 000 LB, 001 LH, 010 LW, 100 LBU, 101 LHU
// Assumes DATA_WIDTH = 32 and an aligned address
// (misaligned loads are stopped in FAULT and never get here).
wire [7:0]  load_byte_sel = axi_rdata[(load_byte_addr * 8) +: 8];
wire [15:0] load_half_sel = axi_rdata[(load_byte_addr[1] * 16) +: 16];

reg [DATA_WIDTH-1:0] load_value_ext;

always @*
begin
    case(load_funct3_r)
        3'b000:  load_value_ext = {{24{load_byte_sel[7]}},  load_byte_sel};  // LB
        3'b001:  load_value_ext = {{16{load_half_sel[15]}}, load_half_sel};  // LH
        3'b010:  load_value_ext = axi_rdata;                                 // LW
        3'b100:  load_value_ext = {24'b0, load_byte_sel};                    // LBU
        3'b101:  load_value_ext = {16'b0, load_half_sel};                    // LHU
        default: load_value_ext = axi_rdata;                                 // not expected
    endcase
end

// ---------------- Main FSM ----------------
always @(posedge clk or negedge rst_n)
begin

    if(!rst_n)
    begin

        state <= IDLE;

        // Read address channel
        axi_araddr  <= {ADDR_WIDTH{1'b0}};
        axi_arvalid <= 1'b0;

        // Write address channel
        axi_awaddr  <= {ADDR_WIDTH{1'b0}};
        axi_awvalid <= 1'b0;

        // Write data channel
        axi_wdata   <= {DATA_WIDTH{1'b0}};
        axi_wstrb   <= {(DATA_WIDTH/8){1'b0}};
        axi_wvalid  <= 1'b0;

        // Handshake flags
        aw_hs_done <= 1'b0;
        w_hs_done  <= 1'b0;

        load_funct3_r  <= 3'b000;
        load_byte_addr <= 2'b00;

        load_data   <= {DATA_WIDTH{1'b0}};
        load_fault  <= 1'b0;
        store_fault <= 1'b0;

    end
    else
    begin

        // Faults are 1-cycle pulses: clear every cycle, set only on an AXI error.
        // Misaligned accesses do not set these (misalign_load/store handle them),
        // so only one trap is raised.
        load_fault  <= 1'b0;
        store_fault <= 1'b0;

        case(state)

        // ---------------- IDLE ----------------
        IDLE:
        begin

            axi_arvalid <= 1'b0;
            axi_awvalid <= 1'b0;
            axi_wvalid  <= 1'b0;

            // Read request
            if(mem_r && !just_completed)
            begin

                if(misaligned)
                begin
                    load_data <= {DATA_WIDTH{1'b0}};
                    state     <= FAULT;
                end
                else
                begin
                    axi_araddr  <= alu_result;
                    axi_arvalid <= 1'b1;

                    load_funct3_r  <= funct3;           // remember type for extraction
                    load_byte_addr <= alu_result[1:0];

                    state <= READ_ADDR;
                end

            end

            // Write request
            else if(mem_wr && !just_completed)
            begin

                if(misaligned)
                begin
                    state <= FAULT;
                end
                else
                begin
                    axi_awaddr  <= alu_result;
                    axi_awvalid <= 1'b1;

                    axi_wdata   <= wdata_gen;
                    axi_wstrb   <= wstrb_gen;
                    axi_wvalid  <= 1'b1;

                    aw_hs_done <= 1'b0;
                    w_hs_done  <= 1'b0;

                    state <= WRITE_REQ;
                end

            end

        end

        // ---------------- READ_ADDR ----------------
        READ_ADDR:
        begin
            if(axi_arvalid && axi_arready)
            begin
                axi_arvalid <= 1'b0;
                state       <= READ_DATA;
            end
        end

        // ---------------- READ_DATA ----------------
        READ_DATA:
        begin
            if(axi_rvalid && axi_rready)
            begin

                if(axi_rresp == `AXI_RESP_OKAY)
                begin
                    load_data <= load_value_ext;        // good read
                end
                else
                begin
                    load_data  <= {DATA_WIDTH{1'b0}};   // read error
                    load_fault <= 1'b1;
                end

                state <= IDLE;

            end
        end

        // ---------------- WRITE_REQ ----------------
        WRITE_REQ:
        begin

            // Address handshake
            if(!aw_hs_done)
            begin
                if(axi_awvalid && axi_awready)
                begin
                    axi_awvalid <= 1'b0;
                    aw_hs_done  <= 1'b1;
                end
            end

            // Data handshake
            if(!w_hs_done)
            begin
                if(axi_wvalid && axi_wready)
                begin
                    axi_wvalid <= 1'b0;
                    w_hs_done  <= 1'b1;
                end
            end

            // Both done, wait for response
            if(aw_done_now && w_done_now)
            begin
                state <= WRITE_RESP;
            end

        end

        // ---------------- WRITE_RESP ----------------
        WRITE_RESP:
        begin
            if(axi_bvalid && axi_bready)
            begin

                if(axi_bresp != `AXI_RESP_OKAY)
                begin
                    store_fault <= 1'b1;                // write error
                end

                state <= IDLE;

            end
        end

        // ---------------- FAULT ----------------
        // Misaligned access: hold one cycle (keeps stall_d consistent), no AXI traffic
        FAULT:
        begin
            state <= IDLE;
        end

        default:
        begin
            state <= IDLE;
        end

        endcase

    end

end

// ---- TEMP DEBUG: print every data-bus read ----
always @(posedge clk) begin
    if (state==READ_DATA && axi_rvalid && axi_rready) begin
        $display("[DRD] araddr=%h rdata=%h funct3=%b", axi_araddr, axi_rdata, load_funct3_r);
        if ((^axi_rdata) === 1'bx)
            $display("[DRD] ^^^ X on read data above");
    end
end
// ---- END TEMP DEBUG ----

endmodule
