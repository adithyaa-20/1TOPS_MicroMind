`ifndef PCSRCCTRLUNIT_SEQUENCER_SV
`define PCSRCCTRLUNIT_SEQUENCER_SV

class PcSrcCtrlUnit_sequencer extends uvm_sequencer #(PcSrcCtrlUnit_seq_item);
    `uvm_component_utils(PcSrcCtrlUnit_sequencer)

    function new(string name = "PcSrcCtrlUnit_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass

`endif
