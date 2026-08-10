//=====================================================================
// ex_stage_pkg
//
// Mirrors if_stage_pkg's structure: imports shared packages, then
// `includes stage-level class files in dependency order (seq_item ->
// sequencer -> driver/monitor -> agent -> seq -> scoreboard ->
// coverage -> env -> test). Each file below contains both the
// pipeline-agent (Agent 1) and AXI4-Lite-responder-agent (Agent 2)
// classes for its role, per Test Plan Section 2.2.
//
// NOTE: `OPCODE_*`, `ALU_*`, `RESULT_*`, `PC_*` and *_WIDTH macros are
// expected to already be visible here via the real header.vh, which
// ex_stage.f compiles ahead of this package. This package does not
// redefine or guess their values.
//=====================================================================
package ex_stage_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // block-level packages, imported for type visibility (e.g. any
    // shared riscv_pkg types used by DATA_WIDTH/PC_WIDTH-sized fields)
    import riscv_pkg::*;
    import alu_pkg::*;
  import data_bus_pkg::*;
  import lsb_clear_pkg::*;
  import mul_div_pkg::*;
  import pc_src_ctrl_pkg::*;
  import result_mux_pkg::*;

    // ---- local width parameters, mirrored from ExecuteStage's own
    //      parameter list so the pkg's classes don't need an instance
    //      handle just to size fields. ----
    parameter int DATA_WIDTH       = `PC_WIDTH;
    parameter int PC_WIDTH         = `PC_WIDTH;
    parameter int PC_SRC_WIDTH     = `PC_SRC_WIDTH;
    parameter int OPCODE_WIDTH     = 7;
    parameter int FUNCT3_WIDTH     = 3;
    parameter int RESULT_SRC_WIDTH = 3;
    parameter int ALU_CTRL_WIDTH   = 6;

    `include "ExecuteStage_seq_item.sv"
    `include "ExecuteStage_sequencer.sv"
    `include "ExecuteStage_driver.sv"
    `include "ExecuteStage_monitor.sv"
    `include "ExecuteStage_agent.sv"
    `include "ExecuteStage_seq.sv"
    `include "ExecuteStage_scoreboard.sv"
    `include "ExecuteStage_coverage.sv"
    `include "ExecuteStage_env.sv"
    `include "ExecuteStage_test.sv"

endpackage : ex_stage_pkg

