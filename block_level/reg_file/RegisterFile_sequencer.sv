//-----------------------------------------------------------------------
// RegisterFile_sequencer.sv
//-----------------------------------------------------------------------
class RegisterFile_sequencer extends uvm_sequencer #(RegisterFile_seq_item);
    `uvm_component_utils(RegisterFile_sequencer)

    function new(string name = "RegisterFile_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass
