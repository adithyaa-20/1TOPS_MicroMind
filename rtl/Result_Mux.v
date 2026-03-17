module result_mux(
    input  wire [31:0] alu_result,
    input  wire [31:0] rd_mem,
    input  wire [31:0] pc_next,
    input  wire [31:0] pc_target,
    input  wire [31:0] imm_ex,
    input  wire [31:0] md_result,
    input  wire [31:0] csr_rdata,
    input  wire [2:0]  result_src,
    output reg  [31:0] result
);

    always @(*) begin
        case(result_src)
            3'b000: result = alu_result;
            3'b001: result = rd_mem;
            3'b010: result = pc_next;
            3'b011: result = pc_target;
            3'b100: result = imm_ex;
            3'b101: result = md_result;
            3'b110: result = csr_rdata;
            default: result = 32'b0;
        endcase
    end

endmodule