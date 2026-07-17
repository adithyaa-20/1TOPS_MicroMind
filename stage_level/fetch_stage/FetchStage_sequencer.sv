//=============================================================
// FetchStage_sequencer.sv
//=============================================================
`ifndef FETCHSTAGE_SEQUENCER_SV
`define FETCHSTAGE_SEQUENCER_SV

class FetchStage_sequencer extends uvm_sequencer #(FetchStage_seq_item);

  `uvm_component_utils(FetchStage_sequencer)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

endclass : FetchStage_sequencer

`endif
