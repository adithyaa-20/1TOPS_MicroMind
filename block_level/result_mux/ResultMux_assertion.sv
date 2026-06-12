`ifndef RESULTMUX_ASSERTION_SV
`define RESULTMUX_ASSERTION_SV

module ResultMux_assertion (
    input logic        clk,
    input logic [2:0]  result_src_ie,
    input logic [31:0] alu_result,
    input logic [31:0] rd_mem,
    input logic [31:0] pc_next,
    input logic [31:0] pc_target,
    input logic [31:0] imm_ex,
    input logic [31:0] md_result,
    input logic [31:0] csr_rdata,
    input logic [31:0] result
);

    // ResultMux is purely combinational — output settles same cycle as input.
    // Driver applies inputs then waits #1 before next clock edge,
    // so we sample at posedge and check result immediately (no ##1 delay).

    property p_alu_sel;
        @(posedge clk) (result_src_ie == `RESULT_ALU) |-> (result == alu_result);
    endproperty

    property p_mem_sel;
        @(posedge clk) (result_src_ie == `RESULT_MEM) |-> (result == rd_mem);
    endproperty

    property p_pc_next_sel;
        @(posedge clk) (result_src_ie == `RESULT_NEXT_ADDR) |-> (result == pc_next);
    endproperty

    property p_pc_target_sel;
        @(posedge clk) (result_src_ie == `RESULT_TARGET) |-> (result == pc_target);
    endproperty

    property p_imm_ex_sel;
        @(posedge clk) (result_src_ie == `RESULT_IMM_EX) |-> (result == imm_ex);
    endproperty

    property p_md_sel;
        @(posedge clk) (result_src_ie == `RESULT_MD) |-> (result == md_result);
    endproperty

    property p_csr_sel;
        @(posedge clk) (result_src_ie == `RESULT_CSR) |-> (result == csr_rdata);
    endproperty

    property p_default_sel;
        @(posedge clk) (result_src_ie == 3'b111) |-> (result == 32'h0);
    endproperty

    AST_ALU:     assert property (p_alu_sel)       else $error("ASSERT FAIL: ALU mismatch");
    AST_MEM:     assert property (p_mem_sel)       else $error("ASSERT FAIL: MEM mismatch");
    AST_PC_NEXT: assert property (p_pc_next_sel)   else $error("ASSERT FAIL: PC_NEXT mismatch");
    AST_PC_TGT:  assert property (p_pc_target_sel) else $error("ASSERT FAIL: PC_TARGET mismatch");
    AST_IMM_EX:  assert property (p_imm_ex_sel)    else $error("ASSERT FAIL: IMM_EX mismatch");
    AST_MD:      assert property (p_md_sel)        else $error("ASSERT FAIL: MD mismatch");
    AST_CSR:     assert property (p_csr_sel)       else $error("ASSERT FAIL: CSR mismatch");
    AST_DEFAULT: assert property (p_default_sel)   else $error("ASSERT FAIL: DEFAULT mismatch");

    COV_ALU:     cover property (p_alu_sel);
    COV_MEM:     cover property (p_mem_sel);
    COV_PC_NEXT: cover property (p_pc_next_sel);
    COV_PC_TGT:  cover property (p_pc_target_sel);
    COV_IMM_EX:  cover property (p_imm_ex_sel);
    COV_MD:      cover property (p_md_sel);
    COV_CSR:     cover property (p_csr_sel);
    COV_DEFAULT: cover property (p_default_sel);

endmodule

`endif
