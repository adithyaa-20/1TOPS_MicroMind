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
        .rst_n     (dut_if.rst_n),    // direct connection, both active-LOW
        .alu_ctrl  (dut_if.alu_ctrl),
        .rd_1      (dut_if.rd_1),
        .rd_2      (dut_if.rd_2),
        .md_result (dut_if.md_result),
        .md_busy   (dut_if.md_busy)
    );

    bind MulDivUnit MulDivUnit_assertion u_assert (
        .clk        (clk),
        .rst_n      (rst_n),          // pass active-LOW directly
        .alu_ctrl   (alu_ctrl),
        .rd_1       (rd_1),
        .rd_2       (rd_2),
        .md_result  (md_result),
        .md_busy    (md_busy),
        .mul_active (mul_active),
        .div_active (div_active)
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
    initial begin
        #(2_000_000 * CLK_PERIOD);
        `uvm_fatal("WATCHDOG", "Simulation exceeded 2M cycles")
    end
    // VCS coverage on

    initial begin
        run_test("MulDivUnit_final_fix_test");
    end

endmodule
