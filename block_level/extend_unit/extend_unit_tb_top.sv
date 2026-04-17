`ifndef EXTEND_UNIT_TB_TOP_SV
`define EXTEND_UNIT_TB_TOP_SV
//`timescale 1ns/1ps 
// ============================================================
// FILE    : extend_unit_tb_top.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Top-level testbench module for the extend_unit
//==============================================================
`include "extend_unit.v"
`include "uvm_macros.svh"
import uvm_pkg::*;
`include "riscv_pkg.sv"
import riscv_pkg::*;
 
// ── Block-level files ─────────────────────────────────────────
// Included directly here — same pattern as all other blocks.
// +incdir+$(TB_DIR) tells vlog where to find these.
`include "extend_unit_if.sv"
`include "extend_unit_seq_item.sv"
`include "extend_unit_sequencer.sv"
`include "extend_unit_sequences.sv"
`include "extend_unit_driver.sv"
`include "extend_unit_monitor.sv"
`include "extend_unit_scoreboard.sv"
`include "extend_unit_coverage.sv"
`include "extend_unit_agent.sv"
`include "extend_unit_env.sv"
`include "extend_unit_test.sv"
`include "extend_unit_assertions.sv"
 
module extend_unit_tb_top;
 
    // ── Clock generation ──────────────────────────────────────
    logic clk;
    initial clk = 1'b0;
    always #(`CLK_PERIOD / 2) clk = ~clk;   // 100 MHz from defines
 
    // ── Interface instantiation ───────────────────────────────
    extend_unit_if dut_if (.clk(clk));
 
    // ── DUT instantiation ─────────────────────────────────────
    extend_unit u_extend_unit (
        .imm     (dut_if.imm),
        .imm_src (dut_if.imm_src),
        .imm_ex  (dut_if.imm_ex)
    );
 
    // ── SVA bind ─────────────────────────────────────────────
    // Assertions are bound to the DUT instance so they see
    // DUT-internal signals if needed in future extensions.
    bind u_extend_unit extend_unit_assertions u_ext_assert (
        .clk     (dut_if.clk),
        .imm     (imm),
        .imm_src (imm_src),
        .imm_ex  (imm_ex)
    );
 
    // ── UVM config_db: register interface ────────────────────
    // Key = "vif" — matches get() calls in driver and monitor.
    // Wildcard context "uvm_test_top.*" reaches all components.
    initial begin
        uvm_config_db #(virtual extend_unit_if)::set(
            null,
            "uvm_test_top.*",
            "vif",
            dut_if
        );

	//Set UVM Timeout (Fixes the PH_TIMEOUT at 9200)
        // Set to 5 milliseconds to allow large sweeps to finish
        uvm_top.set_timeout(5ms);
 
        // Launch test — name comes from +UVM_TESTNAME on cmdline
        run_test();
    end
 
    // ── Simulation watchdog ───────────────────────────────────
    initial begin
        #(`MAX_SIM_CYCLES * `CLK_PERIOD);
        `uvm_fatal("TIMEOUT",
            $sformatf("Simulation exceeded %0d cycles — possible hang",
                      `MAX_SIM_CYCLES))
    end
 
endmodule
 
`endif // EXTEND_UNIT_TB_TOP_SV
