// ============================================================
// dmem_model.sv
// Behavioral AXI-Lite Slave — Data Memory Model
// Size   : 32KB
// Base   : 0x0002_0000
// Reset  : Active-low asynchronous
// ============================================================
module dmem_model #(
    parameter MEM_DEPTH = 8192,
    parameter BASE_ADDR = 32'h0002_0000
)(
    input  logic        clk,
    input  logic        rst_n,
    input  logic        s_awvalid,
    output logic        s_awready,
    input  logic [31:0] s_awaddr,
    input  logic        s_wvalid,
    output logic        s_wready,
    input  logic [31:0] s_wdata,
    input  logic [3:0]  s_wstrb,
    output logic        s_bvalid,
    input  logic        s_bready,
    output logic [1:0]  s_bresp,
    input  logic        s_arvalid,
    output logic        s_arready,
    input  logic [31:0] s_araddr,
    output logic        s_rvalid,
    input  logic        s_rready,
    output logic [31:0] s_rdata,
    output logic [1:0]  s_rresp
);
    logic [31:0] mem [0:MEM_DEPTH-1];

    // Read-only code window (0 .. BASE_ADDR-1) so data loads from the
    // program image work like Spike's flat memory. Loaded by the TB.
    localparam int ROM_WORDS = BASE_ADDR >> 2;
    logic [31:0] rom [0:ROM_WORDS-1];

    initial begin
        for (int i = 0; i < MEM_DEPTH; i++) mem[i] = 32'h0;
        for (int i = 0; i < ROM_WORDS; i++) rom[i] = 32'h0;
    end

    logic [31:0] waddr_latch;
    logic [31:0] wdata_latch;
    logic [3:0]  wstrb_latch;
    logic        waddr_got, wdata_got;

    typedef enum logic [1:0] { R_IDLE, R_DATA } rstate_t;
    rstate_t rstate;
    logic [31:0] raddr_latch;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s_awready   <= 1'b0;
            s_wready    <= 1'b0;
            s_bvalid    <= 1'b0;
            s_bresp     <= 2'b00;
            waddr_latch <= 32'h0;
            wdata_latch <= 32'h0;
            wstrb_latch <= 4'h0;
            waddr_got   <= 1'b0;
            wdata_got   <= 1'b0;
        end else begin
            s_awready <= 1'b1;
            if (s_awvalid && s_awready && !waddr_got) begin
                waddr_latch <= s_awaddr;
                waddr_got   <= 1'b1;
                s_awready   <= 1'b0;
            end
            s_wready <= 1'b1;
            if (s_wvalid && s_wready && !wdata_got) begin
                wdata_latch <= s_wdata;
                wstrb_latch <= s_wstrb;
                wdata_got   <= 1'b1;
                s_wready    <= 1'b0;
            end
            if (waddr_got && wdata_got) begin
                if (wstrb_latch[0]) mem[(waddr_latch-BASE_ADDR)>>2][7:0]   <= wdata_latch[7:0];
                if (wstrb_latch[1]) mem[(waddr_latch-BASE_ADDR)>>2][15:8]  <= wdata_latch[15:8];
                if (wstrb_latch[2]) mem[(waddr_latch-BASE_ADDR)>>2][23:16] <= wdata_latch[23:16];
                if (wstrb_latch[3]) mem[(waddr_latch-BASE_ADDR)>>2][31:24] <= wdata_latch[31:24];
                s_bvalid  <= 1'b1;
                s_bresp   <= 2'b00;
                waddr_got <= 1'b0;
                wdata_got <= 1'b0;
            end
            if (s_bvalid && s_bready) s_bvalid <= 1'b0;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rstate      <= R_IDLE;
            s_arready   <= 1'b0;
            s_rvalid    <= 1'b0;
            s_rdata     <= 32'h0;
            s_rresp     <= 2'b00;
            raddr_latch <= 32'h0;
        end else begin
            case (rstate)
                R_IDLE: begin
                    s_rvalid  <= 1'b0;
                    s_arready <= 1'b1;
                    if (s_arvalid && s_arready) begin
                        raddr_latch <= s_araddr;
                        s_arready   <= 1'b0;
                        rstate      <= R_DATA;
                    end
                end
                R_DATA: begin
                    s_rdata  <= (raddr_latch < BASE_ADDR) ? rom[raddr_latch>>2]
                                                         : mem[(raddr_latch-BASE_ADDR)>>2];
                    s_rvalid <= 1'b1;
                    s_rresp  <= 2'b00;
                    if (s_rvalid && s_rready) begin
                        s_rvalid <= 1'b0;
                        rstate   <= R_IDLE;
                    end
                end
                default: rstate <= R_IDLE;
            endcase
        end
    end
endmodule
