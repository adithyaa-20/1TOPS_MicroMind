//-----------------------------------------------------------------------
// RegisterFile_pkg.sv
// Bundles all class-based files in correct compile order.
// (Fold this into header.vh if that's where your project keeps it.)
//-----------------------------------------------------------------------
`ifndef REGISTERFILE_PKG_SV
`define REGISTERFILE_PKG_SV

package RegisterFile_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    `include "RegisterFile_seq_item.sv"
    `include "RegisterFile_sequencer.sv"
    `include "RegisterFile_seq.sv"
    `include "RegisterFile_driver.sv"
    `include "RegisterFile_monitor.sv"
    `include "RegisterFile_agent.sv"
    `include "RegisterFile_scoreboard.sv"
    `include "RegisterFile_coverage.sv"
    `include "RegisterFile_env.sv"
    `include "RegisterFile_test.sv"

endpackage

`endif
