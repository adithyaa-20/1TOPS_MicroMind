//=====================================================================
// ExecuteStage_sequencer -- both Agent 1 and Agent 2 sequencers
//=====================================================================
class ex_sequencer extends uvm_sequencer #(ex_seq_item);

    `uvm_component_utils(ex_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass : ex_sequencer

class ex_axi_sequencer extends uvm_sequencer #(ex_axi_seq_item);

    `uvm_component_utils(ex_axi_sequencer)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

endclass : ex_axi_sequencer

