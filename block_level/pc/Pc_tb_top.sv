`include "uvm_macros.svh"
`include "../header_files/header.vh"

import uvm_pkg::*;

`include "Pc_if.sv"
`include "Pc_seq_item.sv"
`include "Pc_sequencer.sv"
`include "Pc_driver.sv"
`include "Pc_monitor.sv"
`include "Pc_agent.sv"
`include "Pc_assertion.sv"
`include "Pc_coverage.sv"
`include "Pc_scoreboard.sv"
`include "Pc_env.sv"
`include "Pc_seq.sv"
`include "Pc_test.sv"

module Pc_tb_top;

    logic clk;

    // Clock generation - 10ns period
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Interface instance
    Pc_if pc_if (.clk(clk));

    // DUT instantiation
    Pc #(
        .PC_WIDTH(`PC_WIDTH)
    ) dut_inst (
        .clk         (clk),
        .rst_n       (pc_if.rst_n),
        .pc_src      (pc_if.pc_src),
        .pc_freeze   (pc_if.pc_freeze),
        .buffer_full (pc_if.buffer_full),
        .pc_target   (pc_if.pc_target),
        .jalr_pc     (pc_if.jalr_pc),
        .mret_pc     (pc_if.mret_pc),
        .trap_pc     (pc_if.trap_pc),
        .pc_current  (pc_if.pc_current),
        .pc_next_in  (pc_if.pc_next_in)
    );

    // Bind assertions to the interface signals
    Pc_assertion assertion_inst (
        .clk         (clk),
        .rst_n       (pc_if.rst_n),
        .pc_src      (pc_if.pc_src),
        .pc_freeze   (pc_if.pc_freeze),
        .buffer_full (pc_if.buffer_full),
        .pc_target   (pc_if.pc_target),
        .jalr_pc     (pc_if.jalr_pc),
        .mret_pc     (pc_if.mret_pc),
        .trap_pc     (pc_if.trap_pc),
        .pc_current  (pc_if.pc_current),
        .pc_next_in  (pc_if.pc_next_in)
    );

    initial begin
        uvm_config_db#(virtual Pc_if)::set(null, "*", "vif", pc_if);
        run_test();
    end

    // Waveform dump
    initial begin
        $dumpfile("pc_waves.vcd");
        $dumpvars(0, Pc_tb_top);
    end

endmodule
