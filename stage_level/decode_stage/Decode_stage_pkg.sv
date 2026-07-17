//==========================================================================
// decode_stage_pkg.sv
// Stage-level package - imports 4 reused block-level UVCs, adds new
// stage-boundary UVC + env/scoreboard/coverage/test.
//==========================================================================
//==========================================================================
// decode_stage_pkg.sv
// Stage-level package - imports 4 reused block-level UVCs, adds new
// stage-boundary UVC + env/scoreboard/coverage/test.
//==========================================================================
package decode_stage_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    // ---------------------------------------------------------------
    // Reused block-level UVCs (agent/driver/monitor/seq_item/coverage
    // travel up unchanged; env/scoreboard/test inside these packages
    // are simply never instantiated at this level)
    // ---------------------------------------------------------------
    import InstructionDecoder_pkg::*;
    import ControlUnit_pkg::*;
    import RegisterFile_pkg::*;
    import extend_unit_pkg::*;

    // ---------------------------------------------------------------
    // New stage-boundary UVC (drives/observes DecodeStage's own I/O)
    // ---------------------------------------------------------------
    `include "Decode_stage_seq_item.sv"
    `include "Decode_stage_mon_item.sv"
    `include "Decode_stage_sequencer.sv"
    `include "Decode_stage_seq.sv"
    `include "Decode_stage_coverage_closure_seq.sv"  // <-- Added here so the type is known!
    `include "Decode_stage_driver.sv"
    `include "Decode_stage_monitor.sv"
    `include "Decode_stage_agent.sv"

    // ---------------------------------------------------------------
    // New stage-level glue
    // ---------------------------------------------------------------
    `include "Decode_stage_scoreboard.sv"
    `include "Decode_stage_coverage.sv"
    `include "Decode_stage_env.sv"
    `include "Decode_stage_test.sv"
    `include "Decode_stage_missing_instr_test.sv"
    `include "Decode_stage_coverage_closure_test.sv"
endpackage : decode_stage_pkg
