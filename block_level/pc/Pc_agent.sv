`ifndef PC_AGENT_SV
`define PC_AGENT_SV

class Pc_agent extends uvm_agent;

    `uvm_component_utils(Pc_agent)

    Pc_driver    driver;
    Pc_sequencer sequencer;
    Pc_monitor   monitor;

    function new(string name = "Pc_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        monitor = Pc_monitor::type_id::create("monitor", this);
        if (get_is_active() == UVM_ACTIVE) begin
            driver    = Pc_driver::type_id::create("driver", this);
            sequencer = Pc_sequencer::type_id::create("sequencer", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass

`endif
