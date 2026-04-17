`ifndef RISCV_BASE_ASSERTIONS_SV
`define RISCV_BASE_ASSERTIONS_SV

// ============================================================
// FILE    : riscv_base_assertions.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Common base assertions shared across ALL 20 blocks
//           NOTE: This file is included OUTSIDE the package
//                 SVA properties cannot be inside packages
//           Block-level assertions (e.g. pc_assertions.sv)
//           are bound directly to their DUT using 'bind'
// ============================================================

// ============================================================
// NOTE:
// This file is intentionally a placeholder at the base level.
// Each block has its OWN assertion module that is bound
// directly to its DUT in the top module:
//
//   bind pc  pc_assertions  u_pc_assert  (...);
//   bind alu alu_assertions u_alu_assert (...);
//   etc.
//
// Common macros for assertion reporting are defined here
// so all block assertion files can use them.
// ============================================================

// ── COMMON ASSERTION MACROS ──────────────────────────────────
// Used inside all block assertion modules

// Assert and report with block name and signal values
`define ASSERT_MSG(NAME, PROP, MSG) \
    NAME: assert property (PROP) \
    else `uvm_error("ASSERT_FAIL", MSG)

// Cover property — ensures assertion trigger condition fires
`define COVER_MSG(NAME, PROP) \
    NAME: cover property (PROP)

`endif // RISCV_BASE_ASSERTIONS_SV
