//------------------------------------------------------------------------
// PrefetchBuffer_vseqr.sv
// Virtual sequencer coordinating both agents (Fetch, Decode). Also holds
// the virtual interface handle so virtual sequences can directly drive
// rst_n / flush_buffer, which are not owned by either agent.
//------------------------------------------------------------------------
class PrefetchBuffer_vseqr extends uvm_sequencer;

    `uvm_component_utils(PrefetchBuffer_vseqr)

    PrefetchBuffer_fetch_sequencer  fetch_sqr;
    PrefetchBuffer_decode_sequencer decode_sqr;
    virtual PrefetchBuffer_if       vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual PrefetchBuffer_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "virtual interface not set for vseqr")
    endfunction

endclass : PrefetchBuffer_vseqr
