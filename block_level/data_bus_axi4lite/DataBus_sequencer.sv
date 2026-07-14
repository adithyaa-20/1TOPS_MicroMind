//=============================================================
// DataBus_sequencer.sv
//=============================================================

`ifndef DATABUS_SEQUENCER_SV
`define DATABUS_SEQUENCER_SV

class DataBus_sequencer extends uvm_sequencer #(DataBus_seq_item);

    `uvm_component_utils(DataBus_sequencer)

    function new(string name = "DataBus_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass

`endif // DATABUS_SEQUENCER_SV
