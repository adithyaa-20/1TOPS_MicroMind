`include "header.vh"
`include "uvm_macros.svh"

import uvm_pkg::*;

`include "MulDivUnit_if.sv"
`include "MulDivUnit_assertions.sv"
`include "MulDivUnit_seq_item.sv"
`include "MulDivUnit_sequencer.sv"
`include "MulDivUnit_driver.sv"
`include "MulDivUnit_monitor.sv"
`include "MulDivUnit_scoreboard.sv"
`include "MulDivUnit_coverage.sv"
`include "MulDivUnit_agent.sv"
`include "MulDivUnit_env.sv"
`include "MulDivUnit_seq.sv"
`include "MulDivUnit_coverage_fix_seq.sv"
`include "MulDivUnit_new_seq.sv"          // NEW
`include "MulDivUnit_test.sv"

module MulDivUnit_tb_top;

    localparam CLK_PERIOD = 10;

    logic clk;
    initial clk = 1'b0;
    always #(CLK_PERIOD/2) clk = ~clk;

    MulDivUnit_if dut_if (.clk(clk));

    MulDivUnit #(
        .DATA_WIDTH  (32),
        .CTRL_WIDTH  (6),
        .COUNT_WIDTH (6)
    ) dut (
        .clk       (clk),
        .rst_n     (dut_if.rst_n),
        .alu_ctrl  (dut_if.alu_ctrl),
        .rd_1      (dut_if.rd_1),
        .rd_2      (dut_if.rd_2),
        .md_result (dut_if.md_result),
        .md_busy   (dut_if.md_busy),
        .md_req    (dut_if.md_req)
    );

    bind MulDivUnit MulDivUnit_assertion u_assert (
        .clk        (clk),
        .rst_n      (rst_n),
        .alu_ctrl   (alu_ctrl),
        .rd_1       (rd_1),
        .rd_2       (rd_2),
        .md_result  (md_result),
        .md_busy    (md_busy),
        .md_req     (md_req),
        .mul_active (mul_active),
        .div_active (div_active),
        .op_issued  (op_issued)
    );

    initial begin
        uvm_config_db #(virtual MulDivUnit_if)::set(
            null, "uvm_test_top.*", "vif", dut_if);
        uvm_top.set_timeout(2_000_000_000, 1);
    end

    initial begin
        $dumpfile("MulDivUnit_tb.vcd");
        $dumpvars(0, MulDivUnit_tb_top);
    end

    // VCS coverage off
    // Raised 2M -> 10M cycles: the extra bulk traffic in the old tests
    // and the larger new tests run far more transactions.
    initial begin
        #(10_000_000 * CLK_PERIOD);
        `uvm_fatal("WATCHDOG", "Simulation exceeded 10M cycles")
    end
    // VCS coverage on

    // Test selected with +UVM_TESTNAME=<name>; falls back to the
    // previous hard-coded default if no plusarg is given.
    string test_name;
    initial begin
        if (!$value$plusargs("UVM_TESTNAME=%s", test_name))
            test_name = "MulDivUnit_final_fix_test";
        run_test(test_name);
    end

endmodule
