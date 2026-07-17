`include "header.vh"
module ResultMux #(
    parameter WIDTH = 32,
    parameter RESULT_SRC_WIDTH = 3
)(
    input  wire [WIDTH-1:0] alu_result,
    input  wire [WIDTH-1:0] rd_mem,
    input  wire [WIDTH-1:0] pc_next,
    input  wire [WIDTH-1:0] pc_target,
    input  wire [WIDTH-1:0] imm_ex,
    input  wire [WIDTH-1:0] md_result,
    input  wire [WIDTH-1:0] csr_rdata,
    input  wire [RESULT_SRC_WIDTH-1:0]       result_src_ie,  
    output reg  [WIDTH-1:0] result
);

always @(*) begin
    case (result_src_ie)
        `RESULT_ALU      : result = alu_result;
        `RESULT_MEM      : result = rd_mem;
        `RESULT_NEXT_ADDR: result = pc_next;
        `RESULT_TARGET   : result = pc_target;
        `RESULT_IMM_EX   : result = imm_ex;
        `RESULT_MD       : result = md_result;
        `RESULT_CSR      : result = csr_rdata;
        default          : result = {WIDTH{1'b0}};
    endcase
end

endmodule
