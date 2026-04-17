`ifndef CU_TB_TOP_SV
`define CU_TB_TOP_SV

// ============================================================
// FILE    : cu_tb_top.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : Top-level testbench module.
//           Responsibilities:
//             1. Generate the TB clock (`CLK_PERIOD from defines)
//             2. Instantiate cu_if and ControlUnit DUT
//             3. Bind cu_assertions to the DUT
//             4. Register the virtual interface in uvm_config_db
//             5. Kick off the UVM run via run_test()
//             6. Provide a simulation watchdog
//
// COMPILE ORDER (for reference):
//   header.vh
//   riscv_defines.sv (includes all base pkg files)
//   cu_if.sv
//   ControlUnit.v
//   cu_assertions.sv
//   cu_seq_item.sv
//   cu_sequence.sv
//   cu_sequencer.sv
//   cu_driver.sv
//   cu_monitor.sv
//   cu_scoreboard.sv
//   cu_coverage.sv
//   cu_agent.sv
//   cu_env.sv
//   cu_test.sv
//   cu_tb_top.sv
//
// RUN EXAMPLES:
//   +UVM_TESTNAME=cu_sanity_test
//   +UVM_TESTNAME=cu_directed_test
//   +UVM_TESTNAME=cu_random_test
//   +UVM_TESTNAME=cu_constrained_test
//   +UVM_TESTNAME=cu_corner_test
//   +UVM_TESTNAME=cu_error_test
//   +UVM_TESTNAME=cu_stress_test
//   +UVM_TESTNAME=cu_regression_test
// ============================================================

//`timescale 1ns/1ps

`include "ControlUnit.v"
`include "uvm_macros.svh"
import uvm_pkg::*;
import riscv_pkg::*;
`include "ControlUnit_if.sv"
`include "ControlUnit_seq_item.sv"
`include "ControlUnit_sequencer.sv"
`include "ControlUnit_seq.sv"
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
    // Period defined in riscv_defines.sv: `CLK_PERIOD = 10 (ns)
    // ─────────────────────────────────────────────────────────
    logic clk;

    initial clk = 1'b0;
    always #(`CLK_PERIOD / 2) clk = ~clk;

    // ─────────────────────────────────────────────────────────
    // INTERFACE INSTANTIATION
    // ─────────────────────────────────────────────────────────
    cu_if cu_vif (.clk(clk));

    // ─────────────────────────────────────────────────────────
    // DUT INSTANTIATION
    // Wire the interface signals to the DUT ports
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
    // The assertion module observes DUT ports directly.
    // Bound signals are wired via the interface for clock.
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
    // Both the driver and monitor retrieve this by name "cu_vif"
    // Empty path "" means available at any hierarchy depth
    // ─────────────────────────────────────────────────────────
    initial begin
        uvm_config_db #(virtual cu_if)::set(
            null,      // context = global
            "*",       // scope   = all components
            "cu_vif",  // name    = key used in get()
            cu_vif     // value   = actual interface
        );
    end

    // ─────────────────────────────────────────────────────────
    // SIMULATION WATCHDOG
    // Prevents runaway simulation in case of UVM stall.
    // Timeout = MAX_SIM_CYCLES × CLK_PERIOD (ns)
    // ─────────────────────────────────────────────────────────
    initial begin
        #(`MAX_SIM_CYCLES * `CLK_PERIOD);
        `uvm_fatal("WATCHDOG",
            $sformatf("Simulation exceeded %0d cycles — ABORT",
                      `MAX_SIM_CYCLES))
        $finish;
    end

    // ─────────────────────────────────────────────────────────
    // UVM TEST KICK-OFF
    // Test name supplied via +UVM_TESTNAME=<test_class_name>
    // Default falls back to cu_regression_test if not specified
    // ─────────────────────────────────────────────────────────
    initial begin
        // Optionally print start banner
        `uvm_info("TB_TOP",
            "\n╔══════════════════════════════════════╗\
             \n║  RISC-V Control Unit UVM Testbench   ║\
             \n║  Block Level Verification Start      ║\
             \n╚══════════════════════════════════════╝",
            UVM_LOW)

        run_test();
    end

    // ─────────────────────────────────────────────────────────
    // OPTIONAL WAVEFORM DUMP (uncomment as needed)
    // ─────────────────────────────────────────────────────────
    // initial begin
    //     $dumpfile("cu_tb.vcd");
    //     $dumpvars(0, cu_tb_top);
    // end

endmodule : cu_tb_top

`endif // CU_TB_TOP_SV
