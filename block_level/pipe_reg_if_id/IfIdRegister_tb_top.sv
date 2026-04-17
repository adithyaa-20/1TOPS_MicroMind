// ============================================================
// FILE    : IfIdRegister_tb_top.sv
// PURPOSE : Top-level testbench with UVM + Assertions + Stimulus
// ============================================================



`include "uvm_macros.svh"
import uvm_pkg::*;

// ── Include order ────────────────────────────────────────────
`include "IfIdRegister_if.sv"
`include "IfIdRegister_assertions.sv"
`include "IfIdRegister_seq_item.sv"
`include "IfIdRegister_sequencer.sv"
`include "IfIdRegister_sequences.sv"
`include "IfIdRegister_driver.sv"
`include "IfIdRegister_monitor.sv"
`include "IfIdRegister_scoreboard.sv"
`include "IfIdRegister_coverage.sv"
`include "IfIdRegister_agent.sv"
`include "IfIdRegister_env.sv"
`include "IfIdRegister_test.sv"

// ────────────────────────────────────────────────────────────
// TOP MODULE
// ────────────────────────────────────────────────────────────
module IfIdRegister_tb_top;

    localparam CLK_PERIOD = 10;
    localparam MAX_CYCLES = 50_000;

    logic clk;

    // Clock generation
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // Interface
    IfIdRegister_if dut_if (.clk(clk));

    // DUT
    IfIdRegister dut (
        .clk(clk),
        .rst_n(dut_if.rst_n),
        .if_id_flush_mux(dut_if.if_id_flush_mux),
        .if_id_stall(dut_if.if_id_stall),
        .instr_out_in(dut_if.instr_out_in),
        .pc_out_in(dut_if.pc_out_in),
        .pc_next_in(dut_if.pc_next_in),
        .buffer_empty_in(dut_if.buffer_empty_in),

        .instr_out(dut_if.instr_out),
        .pc_out(dut_if.pc_out),
        .pc_next(dut_if.pc_next),
        .buffer_empty(dut_if.buffer_empty),

        .instr_19_15(dut_if.instr_19_15),
        .instr_24_20(dut_if.instr_24_20)
    );

    // Assertions
    bind IfIdRegister_tb_top.dut IfIdRegister_assertions u_assert(
        .clk(clk),
        .rst_n(dut_if.rst_n),
        .if_id_flush_mux(dut_if.if_id_flush_mux),
        .if_id_stall(dut_if.if_id_stall),
        .instr_out_in(dut_if.instr_out_in),
        .pc_out_in(dut_if.pc_out_in),
        .pc_next_in(dut_if.pc_next_in),
        .buffer_empty_in(dut_if.buffer_empty_in),
        .instr_out(dut_if.instr_out),
        .pc_out(dut_if.pc_out),
        .pc_next(dut_if.pc_next),
        .buffer_empty(dut_if.buffer_empty),
        .instr_19_15(dut_if.instr_19_15),
        .instr_24_20(dut_if.instr_24_20)
    );

    // UVM setup
    initial begin
        uvm_config_db #(virtual IfIdRegister_if)::set(
            null, "uvm_test_top.*", "vif", dut_if
        );
        run_test();
    end

    // Watchdog
    initial begin
        #(CLK_PERIOD * MAX_CYCLES);
        `uvm_fatal("WATCHDOG", "Timeout!")
    end

    // Dump
    initial begin
        $dumpfile("IfIdRegister_waves.vcd");
        $dumpvars(0, IfIdRegister_tb_top);
    end

endmodule
