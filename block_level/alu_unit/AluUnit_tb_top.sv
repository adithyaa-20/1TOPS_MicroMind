`ifndef ALUUNIT_TB_TOP_SV
`define ALUUNIT_TB_TOP_SV

// ─── Package / include order ─────────────────────────────────────────────────
`include "uvm_macros.svh"
import uvm_pkg::*;

`include "header.vh"
`include "AluUnit_seq_item.sv"
`include "AluUnit_seq.sv"
`include "AluUnit_if.sv"
`include "AluUnit_driver.sv"
`include "AluUnit_sequencer.sv"
`include "AluUnit_monitor.sv"
`include "AluUnit_scoreboard.sv"
`include "AluUnit_coverage.sv"
`include "AluUnit_agent.sv"
`include "AluUnit_env.sv"
`include "AluUnit_test.sv"
`include "AluUnit_assertion.sv"

module AluUnit_tb_top;

    // ─── Clock (used by interface clocking blocks & assertions) ──────────────
    logic clk;
    initial clk = 0;
    always #5 clk = ~clk;   // 100 MHz

    // ─── Bind assertions ─────────────────────────────────────────────────────
bind AluUnit AluUnit_assertion #(
    .WIDTH(WIDTH)
) u_assert (
    .clk          (AluUnit_tb_top.clk),
    .data_1       (data_1),
    .data_2       (data_2),
    .alu_ctrl     (alu_ctrl),
    .alu_result   (alu_result),
    .branch_taken (branch_taken),
    .misalign_load  (misalign_load),   // ADD
    .misalign_store (misalign_store)   // ADD
);
    
    // ─── Interface instantiation ─────────────────────────────────────────────
    AluUnit_if #(.WIDTH(32)) alu_if (.clk(clk));

    // ─── DUT ─────────────────────────────────────────────────────────────────
    AluUnit #(.WIDTH(32)) dut (
        .data_1       (alu_if.data_1),
        .data_2       (alu_if.data_2),
        .alu_ctrl     (alu_if.alu_ctrl),
        .alu_result   (alu_if.alu_result),
        .branch_taken (alu_if.branch_taken),
	.misalign_load  (alu_if.misalign_load),   // ADD
        .misalign_store (alu_if.misalign_store)   // ADD
    );

    // ─── Bind assertions ─────────────────────────────────────────────────────

    // ─── UVM config-db & kick-off ─────────────────────────────────────────────
    initial begin
        uvm_config_db #(virtual AluUnit_if)::set(
            null, "uvm_test_top.*", "vif", alu_if);
        run_test();   // test name via +UVM_TESTNAME=<test>
    end

    // ─── Timeout guard ────────────────────────────────────────────────────────
    initial begin
        #1_000_000;
        `uvm_fatal("TB_TOP", "Simulation timeout!")
    end

endmodule

`endif // ALUUNIT_TB_TOP_SV
