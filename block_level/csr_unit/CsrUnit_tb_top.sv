`include "header.vh"
`include "uvm_macros.svh"

// =============================================================================
// CsrUnit_tb_top.sv
// Top-level testbench module.
// RTL-sync changes: instret_commit wired to DUT; bind map extended with
// funct3, mcycle_reg, minstret_reg and instret_commit for the new assertions.
// =============================================================================

import uvm_pkg::*;

`include "CsrUnit_if.sv"
`include "CsrUnit_seq_item.sv"
`include "CsrUnit_sequencer.sv"
`include "CsrUnit_driver.sv"
`include "CsrUnit_monitor.sv"
`include "CsrUnit_agent.sv"
`include "CsrUnit_coverage.sv"
`include "CsrUnit_scoreboard.sv"
`include "CsrUnit_env.sv"
`include "CsrUnit_seq.sv"
`include "CsrUnit_test.sv"
`include "CsrUnit_assertion.sv"

module CsrUnit_tb_top;

    import uvm_pkg::*;

    logic clk = 1'b0;
    always #5ns clk = ~clk;

    CsrUnit_if vif (.clk(clk));

    CsrUnit #(
        .DATA_WIDTH (32),
        .REG_ADDR_W (5)
    ) dut (
        .clk             (clk),
        .rst_n           (vif.rst_n),
        .irq_software    (vif.irq_software),
        .irq_external    (vif.irq_external),
        .irq_timer       (vif.irq_timer),
        .csr_enable      (vif.csr_enable),
        .csr_addr        (vif.csr_addr),
        .funct3          (vif.funct3),
        .mret            (vif.mret),
        .rd_1            (vif.rd_1),
        .zimm            (vif.zimm),
        .csr_imm_sel     (vif.csr_imm_sel),
        .exception_taken (vif.exception_taken),
        .exception_code  (vif.exception_code),
        .interrupt_taken (vif.interrupt_taken),
        .interrupt_code  (vif.interrupt_code),
        .pc_location     (vif.pc_location),
        .mtval_data      (vif.mtval_data),
        .instret_commit  (vif.instret_commit),     // NEW
        .mie_bits        (vif.mie_bits),
        .global_mie      (vif.global_mie),
        .csr_rdata       (vif.csr_rdata),
        .mret_pc         (vif.mret_pc),
        .trap_pc         (vif.trap_pc)
    );

    bind CsrUnit CsrUnit_assertion u_assertion (
        .clk             (clk),
        .rst_n           (rst_n),
        .csr_enable      (csr_enable),
        .csr_addr        (csr_addr),
        .funct3          (funct3),                 // NEW
        .mret            (mret),
        .exception_taken (exception_taken),
        .interrupt_taken (interrupt_taken),
        .pc_location     (pc_location),
        .mstatus_reg     (mstatus_reg),
        .mepc_reg        (mepc_reg),
        .mcause_reg      (mcause_reg),
        .mtval_reg       (mtval_reg),
        .mtvec_reg       (mtvec_reg),
        .mip_msip_reg    (mip_msip_reg),
        .mip_mtip_reg    (mip_mtip_reg),
        .mip_meip_reg    (mip_meip_reg),
        .mcycle_reg      (mcycle_reg),             // NEW
        .minstret_reg    (minstret_reg),           // NEW
        .mie_bits        (mie_bits),
        .global_mie      (global_mie),
        .csr_rdata       (csr_rdata),
        .mret_pc         (mret_pc),
        .trap_pc         (trap_pc),
        .exception_code  (exception_code),
        .interrupt_code  (interrupt_code),
        .rd_1            (rd_1),
        .zimm            (zimm),
        .csr_imm_sel     (csr_imm_sel),
        .csr_wdata_in    (csr_wdata_in),
        .irq_software    (irq_software),
        .irq_timer       (irq_timer),
        .irq_external    (irq_external),
        .instret_commit  (instret_commit)          // NEW
    );

    initial begin
        uvm_config_db#(virtual CsrUnit_if)::set(null, "*", "vif", vif);
        run_test();
    end

    // Safety timeout. Raised from 50ms: the regression now contains ~600k+
    // cycles at 10ns/cycle plus the new long tests.
    // VCS coverage off
    initial begin
        #200ms;
        `uvm_fatal("TB_TOP", "Global timeout reached — simulation did not finish")
    end
    // VCS coverage on

endmodule : CsrUnit_tb_top
