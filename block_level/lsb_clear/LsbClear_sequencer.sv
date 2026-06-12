`ifndef LSBCLEAR_SEQUENCER_SV
`define LSBCLEAR_SEQUENCER_SV

class LsbClear_sequencer #(parameter WIDTH = 32) extends uvm_sequencer #(LsbClear_seq_item #(WIDTH));
    `uvm_component_param_utils(LsbClear_sequencer #(WIDTH))

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
endclass

`endif
