// ============================================================
// TrapHandler_agent.sv — UVM Agent
// ============================================================

class TrapHandler_agent extends uvm_agent;

    `uvm_component_utils(TrapHandler_agent)

    TrapHandler_driver    driver;
    TrapHandler_monitor   monitor;
    TrapHandler_sequencer sequencer;

    uvm_analysis_port #(TrapHandler_seq_item) ap;

    function new(string name = "TrapHandler_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap        = new("ap", this);
        monitor   = TrapHandler_monitor::type_id::create("monitor", this);
        if (get_is_active() == UVM_ACTIVE) begin
            driver    = TrapHandler_driver::type_id::create("driver", this);
            sequencer = TrapHandler_sequencer::type_id::create("sequencer", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        monitor.ap.connect(ap);
        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass : TrapHandler_agent
