`ifndef INST_DECODER_TB_TOP_SV
`define INST_DECODER_TB_TOP_SV
 
// ============================================================
// FILE    : inst_decoder_tb_top.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Top-level testbench module for inst_decoder
// ============================================================
// `include "inst_decoder.sv"
`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*; 
//`include "riscv_pkg.sv"
import riscv_pkg::*;
 
// ── Block-level TB files (included directly, no sub-package) ─
//
//`include"inst_decoder.v"
`include "inst_decoder_if.sv"
`include "inst_decoder_seq_item.sv"
`include "inst_decoder_sequencer.sv"
`include "inst_decoder_sequences.sv"
`include "inst_decoder_driver.sv"
`include "inst_decoder_monitor.sv"
`include "inst_decoder_scoreboard.sv"
`include "inst_decoder_coverage.sv"
`include "inst_decoder_agent.sv"
`include "inst_decoder_env.sv"
`include "inst_decoder_test.sv"
`include "inst_decoder_assertions.sv"
 
module inst_decoder_tb_top;
 
    // ── Clock generation ──────────────────────────────────────
    logic clk;
    initial clk = 1'b0;
    always #(`CLK_PERIOD / 2) clk = ~clk;
 
    // ── Interface instantiation ───────────────────────────────
    inst_decoder_if dut_if (.clk(clk));
 
    // ── DUT instantiation ─────────────────────────────────────
    inst_decoder u_inst_decoder (
        .inst_out    (dut_if.inst_out),
        .stall_id    (dut_if.stall_id),
        .op_code     (dut_if.op_code),
        .fn_3        (dut_if.fn_3),
        .fn_7        (dut_if.fn_7),
        .rs_1        (dut_if.rs_1),
        .rs_2        (dut_if.rs_2),
        .rd          (dut_if.rd),
        .imm         (dut_if.imm),
        .illegal_inst(dut_if.illegal_inst),
        .ecall       (dut_if.ecall),
        .ebreak      (dut_if.ebreak),
        .csr_enable  (dut_if.csr_enable),
        .mret        (dut_if.mret)
    );
 
    // ── SVA bind ─────────────────────────────────────────────
    bind u_inst_decoder inst_decoder_assertions u_dec_assert (
        .clk         (dut_if.clk),
        .inst_out    (inst_out),
        .stall_id    (stall_id),
        .op_code     (op_code),
        .fn_3        (fn_3),
        .fn_7        (fn_7),
        .rs_1        (rs_1),
        .rs_2        (rs_2),
        .rd          (rd),
        .imm         (imm),
        .illegal_inst(illegal_inst),
        .ecall       (ecall),
        .ebreak      (ebreak),
        .csr_enable  (csr_enable),
        .mret        (mret)
    );
 
    // ── UVM config_db: register interface ────────────────────
    initial begin
        uvm_config_db #(virtual inst_decoder_if)::set(
            null,
            "uvm_test_top.*",
            "vif",
            dut_if
        );
        run_test();
    end
 
    // ── Simulation watchdog ───────────────────────────────────
    initial begin
        #(`MAX_SIM_CYCLES * `CLK_PERIOD);
        `uvm_fatal("TIMEOUT",
            $sformatf("Simulation exceeded %0d cycles",
                      `MAX_SIM_CYCLES))
    end
 
endmodule : inst_decoder_tb_top
 
`endif // INST_DECODER_TB_TOP_SV
 
