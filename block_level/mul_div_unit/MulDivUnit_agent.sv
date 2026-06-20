// ============================================================
// muldiv_agent.sv — UVM Agent for MulDivUnit
// ============================================================
`ifndef MULDIV_AGENT_SV
`define MULDIV_AGENT_SV

class muldiv_agent extends uvm_agent;

    `uvm_component_utils(muldiv_agent)

    // Sub-components
    muldiv_sequencer sqr;
    muldiv_driver    drv;
    muldiv_monitor   mon;

    // Analysis port — pass-through from monitor to env
    uvm_analysis_port #(muldiv_seq_item) ap_port;

    function new(string name = "muldiv_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_port = new("ap_port", this);

        sqr = muldiv_sequencer::type_id::create("sqr", this);
        drv = muldiv_driver::type_id::create("drv", this);
        mon = muldiv_monitor::type_id::create("mon", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        // Connect driver to sequencer
        drv.seq_item_port.connect(sqr.seq_item_export);
        // Connect monitor analysis port to agent analysis port
        mon.ap_port.connect(ap_port);
    endfunction

endclass : muldiv_agent

`endif // MULDIV_AGENT_SV
