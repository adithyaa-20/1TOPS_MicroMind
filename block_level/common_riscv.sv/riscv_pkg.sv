`ifndef RISCV_PKG_SV
`define RISCV_PKG_SV
//`timescale 1ns/1ps
// ============================================================
// FILE    : riscv_pkg.sv
// PROJECT : RISC-V RV32IM Custom 3-Stage Pipeline
// PURPOSE : Master UVM package — wraps ALL common shared files
//           Every block-level TB file uses only ONE import:
//             `include "riscv_pkg.sv"
//              import riscv_pkg::*;
// ============================================================

// ── STEP 1: UVM infrastructure ──────────────────────────────
`include "uvm_macros.svh"

package riscv_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // ── STEP 2: Defines & Macros ────────────────────────────
    // Must be first — all other files depend on these
    `include "riscv_defines.sv"

    // ── STEP 3: Base Transaction ─────────────────────────────
    // Must be before sequence, driver, monitor, scoreboard
    `include "riscv_base_seq_item.sv"

    // ── STEP 4: Base Sequence ────────────────────────────────
    // Must be before test (tests create sequences)
    `include "riscv_base_sequence.sv"

    // ── STEP 5: Base Sequencer ───────────────────────────────
    // Must be before agent (agent instantiates sequencer)
    `include "riscv_base_sequencer.sv"

    // ── STEP 6: Base Driver ──────────────────────────────────
    // Must be before agent
    `include "riscv_base_driver.sv"

    // ── STEP 7: Base Monitor ─────────────────────────────────
    // Must be before agent and env
    `include "riscv_base_monitor.sv"

    // ── STEP 8: Base Scoreboard ──────────────────────────────
    // Must be before env
    `include "riscv_base_scoreboard.sv"

    // ── STEP 9: Base Coverage ────────────────────────────────
    // Must be before env
    `include "riscv_base_coverage.sv"

    // ── STEP 10: Base Agent ──────────────────────────────────
    // Must be before env (env instantiates agent)
    `include "riscv_base_agent.sv"

    // ── STEP 11: Base Environment ────────────────────────────
    // Must be before test (test instantiates env)
    `include "riscv_base_env.sv"

    // ── STEP 12: Base Test ───────────────────────────────────
    // Top of UVM hierarchy — last in compile order
    `include "riscv_base_test.sv"

endpackage

// ── STEP 13: Base Assertions ─────────────────────────────────
// Outside package — SVA properties cannot be inside packages
`include "riscv_base_assertions.sv"

`endif // RISCV_PKG_SV
