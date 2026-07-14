//------------------------------------------------------------------------
// PrefetchBuffer_agent.sv
// Agent 1 - Fetch Agent (active, seq+driver)
// Agent 2 - Decode Agent (active, seq+driver)
//------------------------------------------------------------------------
class PrefetchBuffer_fetch_agent extends uvm_agent;

    `uvm_component_utils(PrefetchBuffer_fetch_agent)

    PrefetchBuffer_fetch_sequencer sqr;
    PrefetchBuffer_fetch_driver    drv;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sqr = PrefetchBuffer_fetch_sequencer::type_id::create("sqr", this);
        drv = PrefetchBuffer_fetch_driver::type_id::create("drv", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass : PrefetchBuffer_fetch_agent


class PrefetchBuffer_decode_agent extends uvm_agent;

    `uvm_component_utils(PrefetchBuffer_decode_agent)

    PrefetchBuffer_decode_sequencer sqr;
    PrefetchBuffer_decode_driver    drv;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sqr = PrefetchBuffer_decode_sequencer::type_id::create("sqr", this);
        drv = PrefetchBuffer_decode_driver::type_id::create("drv", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass : PrefetchBuffer_decode_agent
