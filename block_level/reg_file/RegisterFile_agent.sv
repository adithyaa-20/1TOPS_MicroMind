//-----------------------------------------------------------------------
// RegisterFile_agent.sv
//-----------------------------------------------------------------------
class RegisterFile_agent extends uvm_agent;
    `uvm_component_utils(RegisterFile_agent)

    RegisterFile_driver    driver;
    RegisterFile_sequencer sequencer;
    RegisterFile_monitor   monitor;

    function new(string name = "RegisterFile_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        monitor = RegisterFile_monitor::type_id::create("monitor", this);
        if (get_is_active() == UVM_ACTIVE) begin
            driver    = RegisterFile_driver::type_id::create("driver", this);
            sequencer = RegisterFile_sequencer::type_id::create("sequencer", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass
