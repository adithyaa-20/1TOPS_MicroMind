`ifndef HAZARD_TB_TOP_SV
`define HAZARD_TB_TOP_SV

// ============================================================
// FILE    : HazardUnit_tb_top.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : Top-level testbench module.
// ============================================================

`include "header.vh"
`include "HazardUnit.v"
`include "uvm_macros.svh"
import uvm_pkg::*;
`include "HazardUnit_if.sv"
`include "HazardUnit_seq_item.sv"
`include "HazardUnit_sequencer.sv"
`include "HazardUnit_seq.sv"
`include "HazardUnit_driver.sv"
`include "HazardUnit_monitor.sv"
`include "HazardUnit_scoreboard.sv"
`include "HazardUnit_coverage.sv"
`include "HazardUnit_agent.sv"
`include "HazardUnit_env.sv"
`include "HazardUnit_test.sv"
`include "HazardUnit_assertion.sv"

module hazard_tb_top;

    // ─────────────────────────────────────────────────────────
    // CLOCK GENERATION
    // ─────────────────────────────────────────────────────────
    logic clk;

    // VCS coverage off
    initial clk = 1'b0;
    always #(`CLK_PERIOD / 2) clk = ~clk;
    // VCS coverage on

    // ─────────────────────────────────────────────────────────
    // INTERFACE INSTANTIATION
    // ─────────────────────────────────────────────────────────
    hazard_if hazard_vif (.clk(clk));

    // ─────────────────────────────────────────────────────────
    // DUT INSTANTIATION
    // ─────────────────────────────────────────────────────────
    HazardUnit dut (
        // Inputs
        .inst_19_15   (hazard_vif.inst_19_15),
        .inst_24_20   (hazard_vif.inst_24_20),
        .rd_ie        (hazard_vif.rd_ie),
        .stall_i      (hazard_vif.stall_i),
        .stall_d      (hazard_vif.stall_d),
        .reg_wr       (hazard_vif.reg_wr),
        .mem_r        (hazard_vif.mem_r),
        .buffer_empty (hazard_vif.buffer_empty),
        .use_rs1      (hazard_vif.use_rs1),
        .use_rs2      (hazard_vif.use_rs2),
        .md_busy      (hazard_vif.md_busy),
        .trap_flush   (hazard_vif.trap_flush),
        .pc_src       (hazard_vif.pc_src),
	.branch_taken (hazard_vif.branch_taken),
        // Outputs
        .pc_freeze    (hazard_vif.pc_freeze),
        .if_id_flush  (hazard_vif.if_id_flush),
        .if_id_stall  (hazard_vif.if_id_stall),
        .id_ie_flush  (hazard_vif.id_ie_flush),
        .id_ie_stall  (hazard_vif.id_ie_stall),
        .flush_buffer (hazard_vif.flush_buffer),
        .fw_1         (hazard_vif.fw_1),
        .fw_2         (hazard_vif.fw_2),
	.flush_i      (hazard_vif.flush_i)
    );

    // ─────────────────────────────────────────────────────────
    // BIND SVA ASSERTION MODULE TO DUT
    // ─────────────────────────────────────────────────────────
    bind HazardUnit hazard_assertions u_hazard_assert (
        .clk          (hazard_tb_top.clk),
        .inst_19_15   (inst_19_15),
        .inst_24_20   (inst_24_20),
        .rd_ie        (rd_ie),
        .stall_i      (stall_i),
        .stall_d      (stall_d),
        .reg_wr       (reg_wr),
        .mem_r        (mem_r),
        .buffer_empty (buffer_empty),
        .use_rs1      (use_rs1),
        .use_rs2      (use_rs2),
        .md_busy      (md_busy),
        .trap_flush   (trap_flush),
        .pc_src       (pc_src),
	.branch_taken (branch_taken),
        .pc_freeze    (pc_freeze),
        .if_id_flush  (if_id_flush),
        .if_id_stall  (if_id_stall),
        .id_ie_flush  (id_ie_flush),
        .id_ie_stall  (id_ie_stall),
        .flush_buffer (flush_buffer),
        .fw_1         (fw_1),
        .fw_2         (fw_2),
	.flush_i      (flush_i)
    );

    // ─────────────────────────────────────────────────────────
    // REGISTER VIRTUAL INTERFACE IN UVM CONFIG_DB
    // ─────────────────────────────────────────────────────────
    // VCS coverage off
    initial begin
        uvm_config_db #(virtual hazard_if)::set(
            null,
            "*",
            "hazard_vif",
            hazard_vif
        );
    end
    // VCS coverage on

    // ─────────────────────────────────────────────────────────
    // SIMULATION WATCHDOG
    // ─────────────────────────────────────────────────────────
    // VCS coverage off
    initial begin
        #(`MAX_SIM_CYCLES * `CLK_PERIOD);
        `uvm_fatal("WATCHDOG",
            $sformatf("Simulation exceeded %0d cycles — ABORT",
                      `MAX_SIM_CYCLES))
        $finish;
    end
    // VCS coverage on

    // ─────────────────────────────────────────────────────────
    // UVM TEST KICK-OFF
    // ─────────────────────────────────────────────────────────
    // VCS coverage off
    initial begin
        `uvm_info("TB_TOP",
            "\n╔══════════════════════════════════════════╗\
             \n║  RISC-V HazardUnit UVM Testbench         ║\
             \n║  Block Level Verification Start          ║\
             \n╚══════════════════════════════════════════╝",
            UVM_LOW)
        run_test();
    end
    // VCS coverage on

endmodule : hazard_tb_top

`endif // HAZARD_TB_TOP_SV
