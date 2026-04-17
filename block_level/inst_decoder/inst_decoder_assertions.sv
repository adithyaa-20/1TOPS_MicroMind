`ifndef INST_DECODER_ASSERTIONS_SV
`define INST_DECODER_ASSERTIONS_SV
 
// ============================================================
// FILE    : inst_decoder_assertions.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : SVA assertions A01–A09 from verification plan
//           Bound to DUT in tb_top (outside package —
//           same convention as riscv_base_assertions.sv)
//
//   A01: stall=1 → ALL outputs = 0
//   A02: illegal_inst=1 → op_code not in valid set
//   A03: SYSTEM flags are one-hot-or-zero (mutual exclusion)
//   A04: R-type fn_7 == inst_out[31:25]
//   A05: S-type imm == {inst[31:25], inst[11:7]}
//   A06: B-type imm == {inst[31],inst[7],inst[30:25],inst[11:8]}
//   A07: JAL imm == {inst[31],inst[19:12],inst[20],inst[30:21]}
//   A08: csr_enable=1 → inst[14:12] ≠ 3'b000
//   A09: No X/Z on any DUT output
// ============================================================
 
`include "riscv_pkg.sv"
 
module inst_decoder_assertions (
    input  logic        clk,
    input  logic [31:0] inst_out,
    input  logic        stall_id,
    input  logic [6:0]  op_code,
    input  logic [2:0]  fn_3,
    input  logic [6:0]  fn_7,
    input  logic [4:0]  rs_1,
    input  logic [4:0]  rs_2,
    input  logic [4:0]  rd,
    input  logic [31:0] imm,
    input  logic        illegal_inst,
    input  logic        ecall,
    input  logic        ebreak,
    input  logic        csr_enable,
    input  logic        mret
);
 
    import riscv_pkg::*;
    default clocking cb @(posedge clk); endclocking
 
    // ── A01: stall=1 → ALL outputs must be zero ───────────────
    `ASSERT_MSG(a01_stall_zeros,
        stall_id |-> (op_code      == 7'h0  &&
                      fn_3         == 3'h0  &&
                      fn_7         == 7'h0  &&
                      rs_1         == 5'h0  &&
                      rs_2         == 5'h0  &&
                      rd           == 5'h0  &&
                      imm          == 32'h0 &&
                      illegal_inst == 1'b0  &&
                      ecall        == 1'b0  &&
                      ebreak       == 1'b0  &&
                      csr_enable   == 1'b0  &&
                      mret         == 1'b0),
        "A01 FAIL: stall=1 but some output is non-zero")
 
    // ── A02: illegal_inst=1 → op_code not in valid set ────────
    a02_illegal_opcode: assert property (
    illegal_inst |-> !(op_code inside {
        `OPC_R_TYPE, `OPC_I_ARITH, `OPC_LOAD,
        `OPC_STORE,  `OPC_BRANCH,  `OPC_LUI,
        `OPC_JAL,    `OPC_SYSTEM})
) else `uvm_error("ASSERT_FAIL",
    "A02 FAIL: illegal_inst=1 but opcode is in valid set");
 
    // ── A03: SYSTEM flags — one-hot-or-zero ───────────────────
    `ASSERT_MSG(a03_flag_onehot,
        $onehot0({ecall, ebreak, mret, csr_enable, illegal_inst}),
        "A03 FAIL: multiple exception/decode flags asserted simultaneously")
 
    // ── A04: R-type fn_7 matches instruction bits ─────────────
    `ASSERT_MSG(a04_rtype_fn7,
        (!stall_id && op_code == `OPC_R_TYPE) |->
            (fn_7 == inst_out[31:25]),
        "A04 FAIL: R-type fn_7 != inst_out[31:25]")
 
    // ── A05: S-type immediate assembly ────────────────────────
    `ASSERT_MSG(a05_stype_imm,
        (!stall_id && op_code == `OPC_STORE) |->
            (imm == {inst_out[31:25], inst_out[11:7]}),
        "A05 FAIL: S-type imm assembly incorrect")
 
    // ── A06: B-type immediate assembly ────────────────────────
    `ASSERT_MSG(a06_btype_imm,
        (!stall_id && op_code == `OPC_BRANCH) |->
            (imm == {inst_out[31], inst_out[7],
                     inst_out[30:25], inst_out[11:8]}),
        "A06 FAIL: B-type imm assembly incorrect")
 
    // ── A07: JAL immediate assembly ───────────────────────────
    `ASSERT_MSG(a07_jal_imm,
        (!stall_id && op_code == `OPC_JAL) |->
            (imm == {inst_out[31], inst_out[19:12],
                     inst_out[20], inst_out[30:21]}),
        "A07 FAIL: JAL imm assembly incorrect")
 
    // ── A08: csr_enable=1 → funct3 must not be 3'b000 ────────
    `ASSERT_MSG(a08_csr_funct3,
        csr_enable |-> (inst_out[14:12] != 3'b000),
        "A08 FAIL: csr_enable=1 but funct3=0 (should be ECALL/EBREAK/MRET)")
 
    // ── A09: No X or Z on any DUT output ─────────────────────
    `ASSERT_MSG(a09_no_x_z,
        !($isunknown(op_code)    || $isunknown(fn_3)  ||
          $isunknown(fn_7)       || $isunknown(rs_1)  ||
          $isunknown(rs_2)       || $isunknown(rd)    ||
          $isunknown(imm)        || $isunknown(illegal_inst) ||
          $isunknown(ecall)      || $isunknown(ebreak)||
          $isunknown(csr_enable) || $isunknown(mret)),
        "A09 FAIL: X or Z observed on DUT output")
 
    // ── Cover: each assertion trigger condition fires ─────────
    `COVER_MSG(c_stall_seen,stall_id)
    `COVER_MSG(c_illegal_seen,illegal_inst)
    `COVER_MSG(c_ecall_seen,ecall)
    `COVER_MSG(c_ebreak_seen,ebreak)
    `COVER_MSG(c_mret_seen,mret)
    `COVER_MSG(c_csr_seen,csr_enable)
    `COVER_MSG(c_rtype_seen,(!stall_id && op_code == `OPC_R_TYPE))
    `COVER_MSG(c_btype_seen,(!stall_id && op_code == `OPC_BRANCH))
    `COVER_MSG(c_jal_seen,(!stall_id && op_code == `OPC_JAL))
 
endmodule
 
`endif // INST_DECODER_ASSERTIONS_SV
