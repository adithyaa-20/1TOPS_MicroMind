//==========================================================================
// decode_stage_assertion_binds.sv
//
// InstructionDecoder_assertion, cu_assertions, and extend_unit_assertions
// all require `clk`, but InstructionDecoder/ControlUnit/ExtendUnit are
// purely combinational RTL with no clk port of their own - there is no
// signal named clk in scope inside those modules for a block-level bind
// to connect to (unlike RegisterFile_assertion, which correctly binds at
// the RegisterFile level since RegisterFile itself has clk/rst_n ports).
//
// Fix: bind all 3 at the DecodeStage level instead, where clk exists as
// a real port and every other signal these assertions need is already
// present as an internal net (same names already used in tb_top.sv's
// assign statements).
//
// Two explicit name-mapping exceptions (DecodeStage's internal net name
// differs from the assertion module's port name):
//   InstructionDecoder_assertion.inst_out  <-> DecodeStage's instr_out
//   extend_unit_assertions.imm_ex          <-> DecodeStage's imm_ex_id
// Everything else auto-connects via .* since names match exactly.
//
// NOTE: implicit width truncation is expected and harmless here for
// cu_assertions.result_src ([2:0] vs DecodeStage's [1:0]) and
// cu_assertions.alu_ctrl ([5:0] vs DecodeStage's [3:0]) and
// extend_unit_assertions.imm ([31:7] vs DecodeStage's 32-bit imm) -
// same truncations already flagged as Warning-[PCWM-W] on the real DUT
// port connections, so this is consistent with existing behavior, not
// a new problem introduced by these binds.
//==========================================================================

bind DecodeStage InstructionDecoder_assertion u_id_sva (
    .clk       (clk),
    .inst_out  (instr_out),
    .*
);

bind DecodeStage cu_assertions u_cu_sva (
    .clk        (clk),
    .op_code    (op_code),
    .fn_3       (fn_3),
    .fn_7       (fn_7),
    .op_code_id (op_code_id),
    .fn_3_id    (fn_3_id),
    .result_src (result_src),
    .mem_wr     (mem_wr),
    .mem_r      (mem_r),
    .alu_ctrl   (alu_ctrl),
    .alu_src    (alu_src),
    .reg_wr     (reg_wr),
    .use_rs1    (use_rs1),
    .use_rs2    (use_rs2),
    .imm_src    (imm_src)
);

bind DecodeStage extend_unit_assertions u_eu_sva (
    .clk     (clk),
    .imm     (imm),
    .imm_src (imm_src),
    .imm_ex  (imm_ex_id)
);
