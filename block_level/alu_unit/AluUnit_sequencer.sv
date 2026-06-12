`ifndef ALUUNIT_SEQUENCER_SV
`define ALUUNIT_SEQUENCER_SV

class AluUnit_sequencer extends uvm_sequencer #(AluUnit_seq_item);
    `uvm_component_utils(AluUnit_sequencer)

    function new(string name = "AluUnit_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass

`endif // ALUUNIT_SEQUENCER_SV
