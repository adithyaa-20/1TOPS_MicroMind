`include "header.vh"
`include "ResultMux_if.sv"

module ResultMux_tb_top;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // ── Includes (order matters) ──────────────────────────────
    `include "ResultMux_seq_item.sv"
    `include "ResultMux_sequencer.sv"
    `include "ResultMux_driver.sv"
    `include "ResultMux_monitor.sv"
    `include "ResultMux_coverage.sv"
    `include "ResultMux_scoreboard.sv"
    `include "ResultMux_agent.sv"
    `include "ResultMux_env.sv"
    `include "ResultMux_seq.sv"
    `include "ResultMux_test.sv"

    // ── Clock ─────────────────────────────────────────────────
    logic clk;
    initial clk = 0;
    always #5 clk = ~clk; // 100 MHz

    // ── Interface & DUT ──────────────────────────────────────
    ResultMux_if dut_if (.clk(clk));

    ResultMux #(.WIDTH(32)) dut (
        .alu_result    (dut_if.alu_result),
        .rd_mem        (dut_if.rd_mem),
        .pc_next       (dut_if.pc_next),
        .pc_target     (dut_if.pc_target),
        .imm_ex        (dut_if.imm_ex),
        .md_result     (dut_if.md_result),
        .csr_rdata     (dut_if.csr_rdata),
        .result_src_ie (dut_if.result_src_ie),
        .result        (dut_if.result)
    );

    // ── Assertion module instantiation ────────────────────────
    ResultMux_assertion u_assert (
        .clk           (clk),
        .alu_result    (dut_if.alu_result),
        .rd_mem        (dut_if.rd_mem),
        .pc_next       (dut_if.pc_next),
        .pc_target     (dut_if.pc_target),
        .imm_ex        (dut_if.imm_ex),
        .md_result     (dut_if.md_result),
        .csr_rdata     (dut_if.csr_rdata),
        .result_src_ie (dut_if.result_src_ie),
        .result        (dut_if.result)
    );

    // ── UVM kickoff ───────────────────────────────────────────
    // +UVM_TESTNAME=<test> selects a test; with no plusarg the original
    // combined ResultMux_test runs, exactly as before.
    initial begin
        uvm_config_db #(virtual ResultMux_if)::set(null, "uvm_test_top.*", "vif", dut_if);
        if ($test$plusargs("UVM_TESTNAME")) run_test();
        else                                run_test("ResultMux_test");
    end
endmodule
