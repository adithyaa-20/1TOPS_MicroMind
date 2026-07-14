//------------------------------------------------------------------------
// PrefetchBuffer_tb_top.sv
// Testbench top: clock generation, DUT instantiation, interface binding,
// whitebox internal-signal taps, assertion bind, and UVM run_test().
//------------------------------------------------------------------------
`timescale 1ns/1ps

import uvm_pkg::*;
`include "uvm_macros.svh"
import PrefetchBuffer_pkg::*;

module PrefetchBuffer_tb_top;

    bit clk;

    // 10ns period clock
    initial clk = 0;
    always #5 clk = ~clk;

    PrefetchBuffer_if pb_if (.clk(clk));

    // DUT instantiation
    PrefetchBuffer dut (
        .clk             (clk),
        .rst_n           (pb_if.rst_n),
        .flush_buffer    (pb_if.flush_buffer),
        .PC_Current      (pb_if.PC_Current),
        .instr_fetch_out (pb_if.instr_fetch_out),
        .fetch_valid     (pb_if.fetch_valid),
        .read_enable     (pb_if.read_enable),
        .Buffer_full     (pb_if.Buffer_full),
        .Buffer_Empty_in (pb_if.Buffer_Empty_in),
        .inst_out_in     (pb_if.inst_out_in),
        .PC_out_in       (pb_if.PC_out_in)
    );

    // Whitebox taps: expose internal pointer/count state for coverage
    assign pb_if.wb_wr_ptr = dut.wr_ptr;
    assign pb_if.wb_rd_ptr = dut.rd_ptr;
    assign pb_if.wb_count  = dut.count;

    // Bind SVA assertions (A01-A16) directly into the DUT for hierarchical
    // access to wr_ptr/rd_ptr/count/fifo_write/fifo_read.
    bind PrefetchBuffer PrefetchBuffer_assertion u_pb_assert (
        .clk             (clk),
        .rst_n           (rst_n),
        .flush_buffer    (flush_buffer),
        .PC_Current      (PC_Current),
        .instr_fetch_out (instr_fetch_out),
        .fetch_valid     (fetch_valid),
        .read_enable     (read_enable),
        .Buffer_full     (Buffer_full),
        .Buffer_Empty_in (Buffer_Empty_in),
        .inst_out_in     (inst_out_in),
        .PC_out_in       (PC_out_in),
        .wr_ptr          (wr_ptr),
        .rd_ptr          (rd_ptr),
        .count           (count),
        .fifo_write      (fifo_write),
        .fifo_read       (fifo_read)
    );

    initial begin
        uvm_config_db#(virtual PrefetchBuffer_if)::set(null, "*", "vif", pb_if);
        run_test();
    end

    // Safety timeout so a hung sequence doesn't run forever
    initial begin
        #50ms;
        `uvm_fatal("TIMEOUT", "Global simulation timeout reached")
    end

endmodule : PrefetchBuffer_tb_top
