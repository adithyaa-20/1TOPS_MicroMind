// ============================================================
// FILE    : IdIeRegister_tb_top.sv
// DUT     : IdIeRegister
// PURPOSE : Testbench top module.
// ============================================================



`include "uvm_macros.svh"
import uvm_pkg::*;

// ── Include all UVM TB files in compile order ─────────────────
`include "IdIeRegister_if.sv"
`include "IdIeRegister_seq_item.sv"
`include "IdIeRegister_sequencer.sv"
`include "IdIeRegister_sequences.sv"
`include "IdIeRegister_driver.sv"
`include "IdIeRegister_monitor.sv"
`include "IdIeRegister_scoreboard.sv"
`include "IdIeRegister_coverage.sv"
`include "IdIeRegister_agent.sv"
`include "IdIeRegister_env.sv"
`include "IdIeRegister_test.sv"
`include "IdIeRegister_assertions.sv"

// ──────────────────────────────────────────────────────────────
// BIND — top-level, outside any module
// IdIeRegister.sv must be compiled BEFORE this file (see run.sh)
// ──────────────────────────────────────────────────────────────
bind IdIeRegister IdIeRegister_assertions u_assert (
    .clk          (clk),
    .rst_n        (rst_n),
    .id_ie_flush  (id_ie_flush),
    .op_code_id   (op_code_id),
    .fn_3_id      (fn_3_id),
    .result_src_id(result_src_id),
    .mem_wr_id    (mem_wr_id),
    .mem_r_id     (mem_r_id),
    .alu_ctrl_id  (alu_ctrl_id),
    .alu_src_id   (alu_src_id),
    .reg_wr_id    (reg_wr_id),
    .rd_1_id      (rd_1_id),
    .rd_2_id      (rd_2_id),
    .rd_id        (rd_id),
    .pc_out_id    (pc_out_id),
    .imm_ex_id    (imm_ex_id),
    .pc_next_id   (pc_next_id),
    .op_code_ie   (op_code_ie),
    .fn_3_ie      (fn_3_ie),
    .result_src_ie(result_src_ie),
    .mem_wr_ie    (mem_wr_ie),
    .mem_r_ie     (mem_r_ie),
    .alu_ctrl_ie  (alu_ctrl_ie),
    .alu_src_ie   (alu_src_ie),
    .reg_wr_ie    (reg_wr_ie),
    .rd_1_ie      (rd_1_ie),
    .rd_2_ie      (rd_2_ie),
    .rd_ie        (rd_ie),
    .pc_out_ie    (pc_out_ie),
    .imm_ex_ie    (imm_ex_ie),
    .pc_next_ie   (pc_next_ie)
);

// ──────────────────────────────────────────────────────────────
// TOP MODULE
// ──────────────────────────────────────────────────────────────
module IdIeRegister_tb_top;

    // ── Clock ─────────────────────────────────────────────────
    localparam CLK_PERIOD = 10;
    logic clk;
    initial clk = 1'b0;
    always #(CLK_PERIOD / 2) clk = ~clk;

    // ── Interface ─────────────────────────────────────────────
    IdIeRegister_if dut_if (.clk(clk));

    // ── DUT instantiation ─────────────────────────────────────
    IdIeRegister #(
        .OP_CODE_W   (7),
        .FN_3_W      (3),
        .RESULT_SRC_W(3),
        .ALU_CTRL_W  (6),
        .DATA_W      (32),
        .RD_W        (5)
    ) dut (
        .clk          (clk),
        .rst_n        (dut_if.rst_n),
        .id_ie_flush  (dut_if.id_ie_flush),
        .op_code_id   (dut_if.op_code_id),
        .fn_3_id      (dut_if.fn_3_id),
        .result_src_id(dut_if.result_src_id),
        .mem_wr_id    (dut_if.mem_wr_id),
        .mem_r_id     (dut_if.mem_r_id),
        .alu_ctrl_id  (dut_if.alu_ctrl_id),
        .alu_src_id   (dut_if.alu_src_id),
        .reg_wr_id    (dut_if.reg_wr_id),
        .rd_1_id      (dut_if.rd_1_id),
        .rd_2_id      (dut_if.rd_2_id),
        .rd_id        (dut_if.rd_id),
        .pc_out_id    (dut_if.pc_out_id),
        .imm_ex_id    (dut_if.imm_ex_id),
        .pc_next_id   (dut_if.pc_next_id),
        .op_code_ie   (dut_if.op_code_ie),
        .fn_3_ie      (dut_if.fn_3_ie),
        .result_src_ie(dut_if.result_src_ie),
        .mem_wr_ie    (dut_if.mem_wr_ie),
        .mem_r_ie     (dut_if.mem_r_ie),
        .alu_ctrl_ie  (dut_if.alu_ctrl_ie),
        .alu_src_ie   (dut_if.alu_src_ie),
        .reg_wr_ie    (dut_if.reg_wr_ie),
        .rd_1_ie      (dut_if.rd_1_ie),
        .rd_2_ie      (dut_if.rd_2_ie),
        .rd_ie        (dut_if.rd_ie),
        .pc_out_ie    (dut_if.pc_out_ie),
        .imm_ex_ie    (dut_if.imm_ex_ie),
        .pc_next_ie   (dut_if.pc_next_ie)
    );

    // ── UVM setup ─────────────────────────────────────────────
    initial begin
        uvm_config_db #(virtual IdIeRegister_if)::set(
            null, "uvm_test_top.*", "vif", dut_if);
        run_test();
    end

    // ── Simulation watchdog ───────────────────────────────────
    localparam MAX_CYCLES = 50_000;
    initial begin
        #(CLK_PERIOD * MAX_CYCLES);
        `uvm_fatal("WATCHDOG",
            $sformatf("Simulation exceeded %0d cycles — possible hang",
            MAX_CYCLES))
    end

    // ── Waveform dump ─────────────────────────────────────────
    initial begin
        $dumpfile("IdIeRegister_waves.vcd");
        $dumpvars(0, IdIeRegister_tb_top);
    end

endmodule : IdIeRegister_tb_top
