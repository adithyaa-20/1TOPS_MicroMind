//=============================================================================
// InstructionFetchUnit_sequencer.sv
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_SEQUENCER_SV
`define INSTRUCTIONFETCHUNIT_SEQUENCER_SV

class InstructionFetchUnit_sequencer extends uvm_sequencer #(InstructionFetchUnit_seq_item);

  `uvm_component_utils(InstructionFetchUnit_sequencer)

  function new(string name = "InstructionFetchUnit_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

endclass

`endif
