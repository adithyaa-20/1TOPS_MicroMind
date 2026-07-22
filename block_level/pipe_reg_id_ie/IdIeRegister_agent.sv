`ifndef IDIEREGISTER_AGENT_SV
`define IDIEREGISTER_AGENT_SV

class IdIeRegister_agent extends uvm_agent;

    `uvm_component_utils(IdIeRegister_agent)

    IdIeRegister_driver    driver;
    IdIeRegister_monitor   monitor;
    IdIeRegister_sequencer sequencer;

    uvm_active_passive_enum is_active = UVM_ACTIVE;

    function new(string name = "IdIeRegister_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(uvm_active_passive_enum)::get(this, "", "is_active", is_active))
            is_active = UVM_ACTIVE;

        monitor = IdIeRegister_monitor::type_id::create("monitor", this);

        if (is_active == UVM_ACTIVE) begin
            driver    = IdIeRegister_driver::type_id::create("driver", this);
            sequencer = IdIeRegister_sequencer::type_id::create("sequencer", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (is_active == UVM_ACTIVE) begin
            driver.seq_item_port.connect(sequencer.seq_item_export);
        end
    endfunction

endclass

`endif
