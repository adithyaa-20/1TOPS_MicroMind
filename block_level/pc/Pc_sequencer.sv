`ifndef PC_SEQUENCER_SV
`define PC_SEQUENCER_SV

class Pc_sequencer extends uvm_sequencer #(Pc_seq_item);

    `uvm_component_utils(Pc_sequencer)

    function new(string name = "Pc_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass

`endif
