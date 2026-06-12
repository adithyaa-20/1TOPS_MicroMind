`ifndef TOP_SV
`define TOP_SV

`include "header.vh"
`include "uvm_macros.svh"
import uvm_pkg::*;
`include "riscv_pkg.sv"
import riscv_pkg::*;
`include "pc_if.sv"
`include "pc_seq_item.sv"
`include "pc_sequences.sv"
`include "pc_driver.sv"
`include "pc_monitor.sv"
`include "pc_scoreboard.sv"
`include "pc_coverage.sv"
`include "pc_assertions.sv"
`include "pc_sequencer.sv"
`include "pc_agent.sv"
`include "pc_env.sv"
`include "pc_tests.sv"

module top;

    // Clock
    reg clk;
    initial clk = 0;
    always #5 clk = ~clk;

    // Interface
    pc_if pif (.clk(clk));

    // Initialize signals
    initial begin
        pif.rst         = 1;      // assert reset
        pif.pc_freeze   = 0;
        pif.buffer_full = 0;
        pif.pc_src      = 3'b000;
        pif.pc_target   = 32'h0;
        pif.jalr_pc     = 32'h0;
        pif.mret_pc     = 32'h0;
        pif.trap_pc     = 32'h0;
        #20;
        pif.rst = 0;              // deassert reset after 2 cycles
    end

    // DUT
    program_counter dut (
        .clk         (pif.clk),
        .rst         (pif.rst),
        .pc_freeze   (pif.pc_freeze),
        .buffer_full (pif.buffer_full),
        .mret_pc     (pif.mret_pc),
        .trap_pc     (pif.trap_pc),
        .pc_target   (pif.pc_target),
        .jalr_pc     (pif.jalr_pc),
        .pc_src      (pif.pc_src),
        .pc_current  (pif.pc_current),
        .pc_next_in  (pif.pc_next)
    );

    // Bind assertions
    bind program_counter pc_assertions u_pc_assert (
        .clk         (clk),
        .rst         (rst),
        .pc_freeze   (pc_freeze),
        .buffer_full (buffer_full),
        .mret_pc     (mret_pc),
        .trap_pc     (trap_pc),
        .pc_target   (pc_target),
        .jalr_pc     (jalr_pc),
        .pc_src      (pc_src),
        .pc_current  (pc_current),
        .pc_next     (pc_next_in)
    );

    // Config DB
    initial begin
        uvm_config_db #(virtual pc_if)::set(
            null, "uvm_test_top.*", "vif", pif
        );
    end

    // Waveform dump
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, top);
    end

    // Watchdog
    initial begin
        #10_000_000;
        `uvm_fatal("WATCHDOG", "Simulation timeout")
    end

    // Run test
    initial begin
        uvm_top.set_timeout(500_000_000, 1);
        run_test("pc_all_tests_test");
    end

endmodule
`endif
