`ifndef HAZARD_SEQUENCER_SV
`define HAZARD_SEQUENCER_SV

// ============================================================
// FILE    : HazardUnit_sequencer.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : UVM sequencer for the HazardUnit.
//           Parameterises uvm_sequencer with hazard_seq_item.
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

class hazard_sequencer extends uvm_sequencer #(hazard_seq_item);

    `uvm_component_utils(hazard_sequencer)

    function new(string name = "hazard_sequencer",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass : hazard_sequencer

`endif // HAZARD_SEQUENCER_SV
