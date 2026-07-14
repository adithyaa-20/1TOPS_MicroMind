`ifndef MULDIVUNIT_SEQUENCER_SV
`define MULDIVUNIT_SEQUENCER_SV

class MulDivUnit_sequencer extends uvm_sequencer #(MulDivUnit_seq_item);
    `uvm_component_utils(MulDivUnit_sequencer)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
endclass

`endif
