`include "uvm_macros.svh"
import uvm_pkg::*;

`include "header.vh"

`include "PcSrcCtrlUnit_seq_item.sv"
`include "PcSrcCtrlUnit_if.sv"
`include "PcSrcCtrlUnit_sequencer.sv"
`include "PcSrcCtrlUnit_driver.sv"
`include "PcSrcCtrlUnit_monitor.sv"
`include "PcSrcCtrlUnit_scoreboard.sv"
`include "PcSrcCtrlUnit_coverage.sv"
`include "PcSrcCtrlUnit_agent.sv"
`include "PcSrcCtrlUnit_env.sv"
`include "PcSrcCtrlUnit_seq.sv"
`include "PcSrcCtrlUnit_test.sv"

module PcSrcCtrlUnit_tb_top;
    

    logic clk;
    initial clk = 0;
    always #5 clk = ~clk;

    PcSrcCtrlUnit_if dut_if (.clk(clk));

    PcSrcCtrlUnit dut (
        .op_code_ie        (dut_if.op_code_ie),
        .branch_taken      (dut_if.branch_taken),
        .trap_taken        (dut_if.trap_taken),
        .inst_decoder_mret (dut_if.inst_decoder_mret),
        .pc_src            (dut_if.pc_src)
    );

    PcSrcCtrlUnit_assertion u_assert (
        .clk               (clk),
        .op_code_ie        (dut_if.op_code_ie),
        .branch_taken      (dut_if.branch_taken),
        .trap_taken        (dut_if.trap_taken),
        .inst_decoder_mret (dut_if.inst_decoder_mret),
        .pc_src            (dut_if.pc_src)
    );

    initial begin
        uvm_config_db #(virtual PcSrcCtrlUnit_if)::set(
            null, "uvm_test_top.*", "vif", dut_if
        );
        run_test("PcSrcCtrlUnit_regression_test");
    end

endmodule
