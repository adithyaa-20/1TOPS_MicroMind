//=============================================================
// DataBus_agent.sv
//=============================================================

`ifndef DATABUS_AGENT_SV
`define DATABUS_AGENT_SV

class DataBus_agent extends uvm_agent;

    `uvm_component_utils(DataBus_agent)

    DataBus_sequencer sequencer;
    DataBus_driver     driver;
    DataBus_monitor     monitor;

    uvm_active_passive_enum is_active = UVM_ACTIVE;

    function new(string name = "DataBus_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        monitor = DataBus_monitor::type_id::create("monitor", this);

        if (is_active == UVM_ACTIVE) begin
            sequencer = DataBus_sequencer::type_id::create("sequencer", this);
            driver     = DataBus_driver::type_id::create("driver", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (is_active == UVM_ACTIVE) begin
            driver.seq_item_port.connect(sequencer.seq_item_export);
        end
    endfunction

endclass

`endif // DATABUS_AGENT_SV
