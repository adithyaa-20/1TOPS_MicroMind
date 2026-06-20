// ============================================================
// muldiv_sequencer.sv — UVM Sequencer for MulDivUnit
// ============================================================
`ifndef MULDIV_SEQUENCER_SV
`define MULDIV_SEQUENCER_SV

class muldiv_sequencer extends uvm_sequencer #(muldiv_seq_item);

    `uvm_component_utils(muldiv_sequencer)

    function new(string name = "muldiv_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass : muldiv_sequencer

`endif // MULDIV_SEQUENCER_SV
