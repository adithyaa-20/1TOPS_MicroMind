//=====================================================================
// ExecuteStage_agent -- Agent 1 (pipeline) and Agent 2 (AXI responder)
//=====================================================================
// monitor (Section 2.2, Agent 1).
//=====================================================================
class ex_agent extends uvm_agent;

    `uvm_component_utils(ex_agent)

    ex_sequencer sqr;
    ex_driver    drv;
    ex_monitor   mon;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon = ex_monitor::type_id::create("mon", this);
        if (get_is_active() == UVM_ACTIVE) begin
            sqr = ex_sequencer::type_id::create("sqr", this);
            drv = ex_driver::type_id::create("drv", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (get_is_active() == UVM_ACTIVE)
            drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass : ex_agent

//=====================================================================
class ex_axi_agent extends uvm_agent;

    `uvm_component_utils(ex_axi_agent)

    ex_axi_sequencer sqr;
    ex_axi_driver     drv;
    ex_axi_monitor    mon;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon = ex_axi_monitor::type_id::create("mon", this);
        if (get_is_active() == UVM_ACTIVE) begin
            sqr = ex_axi_sequencer::type_id::create("sqr", this);
            drv = ex_axi_driver::type_id::create("drv", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (get_is_active() == UVM_ACTIVE)
            drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass : ex_axi_agent

