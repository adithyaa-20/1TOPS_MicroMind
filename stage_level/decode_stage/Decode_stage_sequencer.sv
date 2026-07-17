//==========================================================================
// decode_stage_sequencer.sv
//==========================================================================
class decode_stage_sequencer extends uvm_sequencer #(decode_stage_seq_item);
    `uvm_component_utils(decode_stage_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass : decode_stage_sequencer
