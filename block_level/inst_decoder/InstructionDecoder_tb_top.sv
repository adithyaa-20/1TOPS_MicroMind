`ifndef INSTRUCTIONDECODER_TB_TOP_SV
`define INSTRUCTIONDECODER_TB_TOP_SV

`include "header.vh"

module InstructionDecoder_tb_top;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // -------------------------------------------------------------------------
    // Include all UVM component files
    // -------------------------------------------------------------------------
    `include "InstructionDecoder_seq_item.sv"
    `include "InstructionDecoder_sequencer.sv"
    `include "InstructionDecoder_driver.sv"
    `include "InstructionDecoder_monitor.sv"
    `include "InstructionDecoder_scoreboard.sv"
    `include "InstructionDecoder_coverage.sv"
    `include "InstructionDecoder_seq.sv"
    `include "InstructionDecoder_agent.sv"
    `include "InstructionDecoder_env.sv"
    `include "InstructionDecoder_test.sv"

    // -------------------------------------------------------------------------
    // Interface instantiation
    // -------------------------------------------------------------------------
    InstructionDecoder_if dut_if();

    // -------------------------------------------------------------------------
    // DUT instantiation
    // -------------------------------------------------------------------------
    InstructionDecoder dut (
        .inst_out    (dut_if.inst_out),
        .op_code     (dut_if.op_code),
        .fn_3        (dut_if.fn_3),
        .fn_7        (dut_if.fn_7),
        .rs_1        (dut_if.rs_1),
        .rs_2        (dut_if.rs_2),
        .rd          (dut_if.rd),
        .imm         (dut_if.imm),
        .zimm        (dut_if.zimm),
        .csr_imm_sel (dut_if.csr_imm_sel),
        .illegal_inst(dut_if.illegal_inst),
        .ecall       (dut_if.ecall),
        .ebreak      (dut_if.ebreak),
        .csr_enable  (dut_if.csr_enable),
        .mret        (dut_if.mret)
    );

    // -------------------------------------------------------------------------
    // Assertion module instantiation (bind-style inline)
    // -------------------------------------------------------------------------
    InstructionDecoder_assertion u_assert (
        .clk         (dut_if.clk),
        .inst_out    (dut_if.inst_out),
        .op_code     (dut_if.op_code),
        .fn_3        (dut_if.fn_3),
        .fn_7        (dut_if.fn_7),
        .rs_1        (dut_if.rs_1),
        .rs_2        (dut_if.rs_2),
        .rd          (dut_if.rd),
        .imm         (dut_if.imm),
        .zimm        (dut_if.zimm),
        .csr_imm_sel (dut_if.csr_imm_sel),
        .illegal_inst(dut_if.illegal_inst),
        .ecall       (dut_if.ecall),
        .ebreak      (dut_if.ebreak),
        .csr_enable  (dut_if.csr_enable),
        .mret        (dut_if.mret)
    );

    // -------------------------------------------------------------------------
    // Pass interface to UVM config_db
    // -------------------------------------------------------------------------
    initial begin
        dut_if.clk = 0;
        forever #5 dut_if.clk = ~dut_if.clk;
    end

    initial begin
        uvm_config_db #(virtual InstructionDecoder_if)::set(
            null, "uvm_test_top.*", "vif", dut_if);
        run_test();
    end

    // -------------------------------------------------------------------------
    // Timeout watchdog
    // -------------------------------------------------------------------------
    initial begin
        #5_000_000;
        `uvm_fatal("TIMEOUT", "Simulation exceeded 5ms — check for hang")
    end

    // -------------------------------------------------------------------------
    // Waveform dump
    // -------------------------------------------------------------------------
    initial begin
        $fsdbDumpfile("sim.fsdb");
        $fsdbDumpvars(0, InstructionDecoder_tb_top);
    end

endmodule : InstructionDecoder_tb_top

`endif // INSTRUCTIONDECODER_TB_TOP_SV
