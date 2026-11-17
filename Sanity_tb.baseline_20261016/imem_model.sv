// ============================================================
// imem_model.sv
// Behavioral AXI-Lite Slave — Instruction Memory Model
// Size   : 32KB
// Base   : 0x0001_0000
// Reset  : Active-low asynchronous
// ============================================================
module imem_model #(
    parameter MEM_DEPTH = 8192,
    parameter BASE_ADDR = 32'h0001_0000
)(
    input  logic        clk,
    input  logic        rst_n,
    input  logic        s_arvalid,
    output logic        s_arready,
    input  logic [31:0] s_araddr,
    output logic        s_rvalid,
    input  logic        s_rready,
    output logic [31:0] s_rdata,
    output logic [1:0]  s_rresp
);
    logic [31:0] mem [0:MEM_DEPTH-1];

    typedef enum logic [1:0] { IDLE, RDATA } state_t;
    state_t state;
    logic [31:0] addr_latch;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= IDLE;
            s_arready  <= 1'b0;
            s_rvalid   <= 1'b0;
            s_rdata    <= 32'h0000_0013;
            s_rresp    <= 2'b00;
            addr_latch <= 32'h0;
        end else begin
            case (state)
                IDLE: begin
                    s_rvalid  <= 1'b0;
                    s_arready <= 1'b1;
                    if (s_arvalid && s_arready) begin
                        addr_latch <= s_araddr;
                        s_arready  <= 1'b0;
                        state      <= RDATA;
                    end
                end
                RDATA: begin
                    s_rdata  <= mem[(addr_latch - BASE_ADDR) >> 2];
                    s_rvalid <= 1'b1;
                    s_rresp  <= 2'b00;
                    if (s_rvalid && s_rready) begin
                        s_rvalid <= 1'b0;
                        state    <= IDLE;
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule
