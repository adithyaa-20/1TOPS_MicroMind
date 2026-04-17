`ifndef TOP_SV
`define TOP_SV

`include "pc.v"
`include "uvm_macros.svh"
import uvm_pkg::*;

`include "riscv_pkg.sv"
import riscv_pkg::*;

`include "pc_if.sv"

// UVM files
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
    pc_if pif(.clk(clk));

    // ✅ DUT (FIXED: correct module name)
    program_counter dut (
        .clk        (pif.clk),
        .rst        (pif.rst),
        .pc_freeze  (pif.pc_freeze),
        .buffer_full(pif.buffer_full),
        .mret_pc    (pif.mret_pc),
        .trap_pc    (pif.trap_pc),
        .pc_target  (pif.pc_target),
        .jalr_pc    (pif.jalr_pc),
        .pc_src     (pif.pc_src),
        .pc_current (pif.pc_current),
        .pc_next_in (pif.pc_next)
    );

    // ✅ BIND (FIXED: correct module + signals)
    bind program_counter pc_assertions u_pc_assert (
        .clk        (pif.clk),
        .rst        (pif.rst),
        .pc_freeze  (pif.pc_freeze),
        .buffer_full(pif.buffer_full),
        .mret_pc    (pif.mret_pc),
        .trap_pc    (pif.trap_pc),
        .pc_target  (pif.pc_target),
        .jalr_pc    (pif.jalr_pc),
        .pc_src     (pif.pc_src),
        .pc_current (pif.pc_current),
        .pc_next    (pif.pc_next)
    );

    // Config DB
    initial begin
        uvm_config_db #(virtual pc_if)::set(
            null,
            "uvm_test_top.*",
            "vif",
            pif
        );
    end

    // Dump
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, top);
    end

    // Watchdog
    initial begin
        #(500000 * 10);
        `uvm_fatal("WATCHDOG", "Simulation timeout")
    end

    // Run test
    initial begin
        run_test("pc_all_tests_test");
    end

endmodule

`endif
