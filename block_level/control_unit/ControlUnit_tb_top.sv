`ifndef CU_TB_TOP_SV
`define CU_TB_TOP_SV

`include "ControlUnit.v"
`include "uvm_macros.svh"
import uvm_pkg::*;
import riscv_pkg::*;
`include "ControlUnit_if.sv"
`include "ControlUnit_seq_item.sv"
`include "ControlUnit_sequencer.sv"
`include "ControlUnit_seq.sv"
`include "ControlUnit_seq_ext.sv"
`include "ControlUnit_driver.sv"
`include "ControlUnit_monitor.sv"
`include "ControlUnit_scoreboard.sv"
`include "ControlUnit_coverage.sv"
`include "ControlUnit_agent.sv"
`include "ControlUnit_env.sv"
`include "ControlUnit_test.sv"
`include "ControlUnit_assertion.sv"

module cu_tb_top;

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
    cu_if cu_vif (.clk(clk));

    // VCS coverage off
    initial begin
        cu_vif.op_code = 7'b0;
        cu_vif.fn_3    = 3'b0;
        cu_vif.fn_7    = 7'b0;
    end
    // VCS coverage on

    // ─────────────────────────────────────────────────────────
    // DUT INSTANTIATION
    // ─────────────────────────────────────────────────────────
    ControlUnit dut (
        // Inputs
        .op_code    (cu_vif.op_code),
        .fn_3       (cu_vif.fn_3),
        .fn_7       (cu_vif.fn_7),
        // Outputs
        .op_code_id (cu_vif.op_code_id),
        .fn_3_id    (cu_vif.fn_3_id),
        .result_src (cu_vif.result_src),
        .mem_wr     (cu_vif.mem_wr),
        .mem_r      (cu_vif.mem_r),
        .alu_ctrl   (cu_vif.alu_ctrl),
        .alu_src    (cu_vif.alu_src),
        .reg_wr     (cu_vif.reg_wr),
        .use_rs1    (cu_vif.use_rs1),
        .use_rs2    (cu_vif.use_rs2),
        .imm_src    (cu_vif.imm_src)
    );

    // ─────────────────────────────────────────────────────────
    // BIND SVA ASSERTION MODULE TO DUT
    // ─────────────────────────────────────────────────────────
    bind ControlUnit cu_assertions u_cu_assert (
        .clk        (cu_tb_top.clk),
        .op_code    (op_code),
        .fn_3       (fn_3),
        .fn_7       (fn_7),
        .op_code_id (op_code_id),
        .fn_3_id    (fn_3_id),
        .result_src (result_src),
        .mem_wr     (mem_wr),
        .mem_r      (mem_r),
        .alu_ctrl   (alu_ctrl),
        .alu_src    (alu_src),
        .reg_wr     (reg_wr),
        .use_rs1    (use_rs1),
        .use_rs2    (use_rs2),
        .imm_src    (imm_src)
    );

    // ─────────────────────────────────────────────────────────
    // REGISTER VIRTUAL INTERFACE IN UVM CONFIG_DB
    // ─────────────────────────────────────────────────────────
    // VCS coverage off
    initial begin
        uvm_config_db #(virtual cu_if)::set(
            null,
            "*",
            "cu_vif",
            cu_vif
        );
    end
    // VCS coverage on

    // ─────────────────────────────────────────────────────────
    // SIMULATION WATCHDOG
    // Default budget is `MAX_SIM_CYCLES. The exhaustive tests drive
    // 131,072 vectors (several clocks each), so the run script passes
    // +MAX_CYCLES=<n> to raise the limit per test. Hitting the watchdog
    // is a UVM_FATAL -> the test is reported FAILED (never PASS).
    // ─────────────────────────────────────────────────────────
    // VCS coverage off
    longint unsigned max_cycles;
    initial begin
        max_cycles = `MAX_SIM_CYCLES;
        void'($value$plusargs("MAX_CYCLES=%d", max_cycles));
        #(max_cycles * `CLK_PERIOD);
        `uvm_fatal("WATCHDOG",
            $sformatf("Simulation exceeded %0d cycles — ABORT (raise with +MAX_CYCLES=<n>)",
                      max_cycles))
        $finish;
    end
    // VCS coverage on

    // ─────────────────────────────────────────────────────────
    // UVM TEST KICK-OFF
    // ─────────────────────────────────────────────────────────
    // VCS coverage off
    initial begin
        `uvm_info("TB_TOP",
            "\n╔══════════════════════════════════════╗\
             \n║  RISC-V Control Unit UVM Testbench   ║\
             \n║  Block Level Verification Start      ║\
             \n╚══════════════════════════════════════╝",
            UVM_LOW)
        run_test();
    end
    // VCS coverage on

endmodule : cu_tb_top

`endif // CU_TB_TOP_SV
