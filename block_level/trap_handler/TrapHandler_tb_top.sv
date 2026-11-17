// ============================================================
// TrapHandler_tb_top.sv — Testbench Top
// ============================================================

`include "header.vh"
`timescale 1ns/1ps

module TrapHandler_tb_top;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // ---- Include all UVM files ----
    `include "TrapHandler_seq_item.sv"
    `include "TrapHandler_sequencer.sv"
    `include "TrapHandler_driver.sv"
    `include "TrapHandler_monitor.sv"
    `include "TrapHandler_scoreboard.sv"
    `include "TrapHandler_coverage.sv"
    `include "TrapHandler_agent.sv"
    `include "TrapHandler_env.sv"
    `include "TrapHandler_seq.sv"
    `include "TrapHandler_test.sv"

    // ---- Clock ----
    logic clk;
    initial clk = 0;
    always #5 clk = ~clk;   // 100 MHz

    // ---- Reset ----
    logic rst_n;
    initial begin
        rst_n = 1'b0;
        #12 rst_n = 1'b1;
    end

    // ---- Interface ----
    TrapHandler_if #(.DATA_WIDTH(32)) dut_if (.clk(clk));

    // ---- DUT ----
    TrapHandler #(.DATA_WIDTH(32)) dut (
        .illegal_inst                 (dut_if.illegal_inst),
        .misalign_load                (dut_if.misalign_load),
        .misalign_store               (dut_if.misalign_store),
        .load_fault                   (dut_if.load_fault),
        .store_fault                  (dut_if.store_fault),
        .instruction_access_fault     (dut_if.instruction_access_fault),
        .if_id_pc_out                 (dut_if.if_id_pc_out),
        .id_ex_pc_out                 (dut_if.id_ex_pc_out),
        .current_pc                   (dut_if.current_pc),
        .jalr_pc                      (dut_if.jalr_pc),
        .ecall                        (dut_if.ecall),
        .ebreak                       (dut_if.ebreak),
        .irq_external                 (dut_if.irq_external),
        .irq_timer                    (dut_if.irq_timer),
        .irq_software                 (dut_if.irq_software),
        .inst_out                     (dut_if.inst_out),
        .global_mie                   (dut_if.global_mie),
        .bad_address                  (dut_if.bad_address),
        .instruction_address_misalign (dut_if.instruction_address_misalign),
        .mie_bits                     (dut_if.mie_bits),
        .trap_flush                   (dut_if.trap_flush),
        .trap_taken                   (dut_if.trap_taken),
        .ie_trap                      (dut_if.ie_trap),            // NEW
        .exception_taken              (dut_if.exception_taken),
        .exception_code               (dut_if.exception_code),
        .interrupt_taken              (dut_if.interrupt_taken),
        .interrupt_code               (dut_if.interrupt_code),
        .pc_location                  (dut_if.pc_location),
        .mtval_data                   (dut_if.mtval_data)
    );

    // ---- Bind assertions ----
    bind TrapHandler TrapHandler_assertion #(.DATA_WIDTH(32)) u_assert (
        .clk                          (TrapHandler_tb_top.clk),
        .rst_n                        (TrapHandler_tb_top.rst_n),
        .illegal_inst                 (illegal_inst),
        .misalign_load                (misalign_load),
        .misalign_store               (misalign_store),
        .load_fault                   (load_fault),
        .store_fault                  (store_fault),
        .instruction_access_fault     (instruction_access_fault),
        .if_id_pc_out                 (if_id_pc_out),
        .id_ex_pc_out                 (id_ex_pc_out),
        .current_pc                   (current_pc),
        .jalr_pc                      (jalr_pc),
        .ecall                        (ecall),
        .ebreak                       (ebreak),
        .irq_external                 (irq_external),
        .irq_timer                    (irq_timer),
        .irq_software                 (irq_software),
        .inst_out                     (inst_out),
        .global_mie                   (global_mie),
        .bad_address                  (bad_address),
        .instruction_address_misalign (instruction_address_misalign),
        .mie_bits                     (mie_bits),
        .trap_flush                   (trap_flush),
        .trap_taken                   (trap_taken),
        .ie_trap                      (ie_trap),                   // NEW
        .exception_taken              (exception_taken),
        .exception_code               (exception_code),
        .interrupt_taken              (interrupt_taken),
        .interrupt_code               (interrupt_code),
        .pc_location                  (pc_location),
        .mtval_data                   (mtval_data)
    );

    // ---- Register interface & start UVM ----
    initial begin
        uvm_config_db #(virtual TrapHandler_if)::set(null, "uvm_test_top.*", "vif", dut_if);
        run_test();
    end

    // ---- Timeout watchdog ----
    // 25k random txns + directed ≈ 30k txns x 2 clk x 10 ns ≈ 0.6 ms,
    // so the old 500 us limit would fire. 20 ms leaves ample margin.
    initial begin
        #20_000_000;
        `uvm_fatal("TIMEOUT", "Simulation exceeded 20ms — hung?")
    end

endmodule : TrapHandler_tb_top
