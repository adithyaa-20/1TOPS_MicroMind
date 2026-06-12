`ifndef PCSRCCTRLUNIT_ASSERTION_SV
`define PCSRCCTRLUNIT_ASSERTION_SV

`include "header.vh"

module PcSrcCtrlUnit_assertion (
    input logic       clk,
    input logic [6:0] op_code_ie,
    input logic       branch_taken,
    input logic       trap_taken,
    input logic       inst_decoder_mret,
    input logic [2:0] pc_src
);

    property p_trap_priority;
        @(posedge clk)
        trap_taken |-> (pc_src === `TRAP_PC);
    endproperty

    property p_mret_priority;
        @(posedge clk)
        (!trap_taken && inst_decoder_mret) |-> (pc_src === `MRET_PC);
    endproperty

    property p_jal_target;
        @(posedge clk)
        (!trap_taken && !inst_decoder_mret && op_code_ie === `OPCODE_JAL)
        |-> (pc_src === `PC_TARGET);
    endproperty

    property p_jalr;
        @(posedge clk)
        (!trap_taken && !inst_decoder_mret && op_code_ie === `OPCODE_JALR)
        |-> (pc_src === `JALR_PC);
    endproperty

    property p_branch_taken;
        @(posedge clk)
        (!trap_taken && !inst_decoder_mret &&
         op_code_ie === `OPCODE_BTYPE && branch_taken)
        |-> (pc_src === `PC_TARGET);
    endproperty

    property p_branch_not_taken;
        @(posedge clk)
        (!trap_taken && !inst_decoder_mret &&
         op_code_ie === `OPCODE_BTYPE && !branch_taken)
        |-> (pc_src === `PC_NEXT_IN);
    endproperty

    property p_valid_pc_src;
        @(posedge clk)
        (pc_src inside {`PC_NEXT_IN, `PC_TARGET, `JALR_PC, `TRAP_PC, `MRET_PC});
    endproperty

    assert property (p_trap_priority)    else $error("ASSERT FAIL: trap priority");
    assert property (p_mret_priority)    else $error("ASSERT FAIL: mret priority");
    assert property (p_jal_target)       else $error("ASSERT FAIL: JAL target");
    assert property (p_jalr)             else $error("ASSERT FAIL: JALR");
    assert property (p_branch_taken)     else $error("ASSERT FAIL: branch taken");
    assert property (p_branch_not_taken) else $error("ASSERT FAIL: branch not taken");
    assert property (p_valid_pc_src)     else $error("ASSERT FAIL: invalid pc_src value");

endmodule

`endif
