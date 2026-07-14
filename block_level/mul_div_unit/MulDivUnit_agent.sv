`ifndef MULDIVUNIT_AGENT_SV
`define MULDIVUNIT_AGENT_SV

class MulDivUnit_agent extends uvm_agent;

    `uvm_component_utils(MulDivUnit_agent)

    MulDivUnit_driver               driver;
    MulDivUnit_monitor              monitor;
    MulDivUnit_sequencer            sequencer;
    uvm_analysis_port #(MulDivUnit_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap       = new("ap", this);
        monitor  = MulDivUnit_monitor::type_id::create("monitor", this);
        if (get_is_active() == UVM_ACTIVE) begin
            sequencer = MulDivUnit_sequencer::type_id::create("sequencer", this);
            driver    = MulDivUnit_driver::type_id::create("driver", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
        monitor.ap.connect(ap);
    endfunction

endclass

`endif
