// ============================================================
// TrapHandler_sequencer.sv — UVM Sequencer (pass-through)
// ============================================================

class TrapHandler_sequencer extends uvm_sequencer #(TrapHandler_seq_item);

    `uvm_component_utils(TrapHandler_sequencer)

    function new(string name = "TrapHandler_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass : TrapHandler_sequencer
