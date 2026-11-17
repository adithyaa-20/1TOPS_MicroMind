// Shim: rv_plic_reg_top.sv (lowRISC reggen output) expects a file literally
// named "prim_assert.sv" providing `ASSERT / `ASSERT_PULSE. This repo already
// vendors equivalent macros in common_cells/assertions.svh — re-export them
// instead of duplicating/redefining, to avoid the TMR redefinition conflict.
`ifndef PRIM_ASSERT_SHIM_SV
`define PRIM_ASSERT_SHIM_SV
`include "common_cells/assertions.svh"
`endif
