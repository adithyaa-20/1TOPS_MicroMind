`ifndef DATABUS_AXI4LITE_AGENT_SV
`define DATABUS_AXI4LITE_AGENT_SV

class req_agent extends uvm_agent;

    `uvm_component_utils(req_agent)

    req_sequencer sqr;
    req_driver    drv;
    req_monitor   mon;

    uvm_active_passive_enum is_active = UVM_ACTIVE;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon = req_monitor::type_id::create("mon", this);
        if (is_active == UVM_ACTIVE) begin
            sqr = req_sequencer::type_id::create("sqr", this);
            drv = req_driver::type_id::create("drv", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (is_active == UVM_ACTIVE)
            drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction

endclass

class axi_sd_agent extends uvm_agent;

    `uvm_component_utils(axi_sd_agent)

    axi_sd_sequencer sqr;
    axi_sd_driver     drv;
    axi_monitor       mon;

    uvm_active_passive_enum is_active = UVM_ACTIVE;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon = axi_monitor::type_id::create("mon", this);
        if (is_active == UVM_ACTIVE) begin
            sqr = axi_sd_sequencer::type_id::create("sqr", this);
            drv = axi_sd_driver::type_id::create("drv", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (is_active == UVM_ACTIVE) begin
            // Both the read-channel and write-channel forked processes
            // in axi_sd_driver pull independently from the same
            // subordinate sequencer.
            drv.read_port.connect(sqr.seq_item_export);
            drv.write_port.connect(sqr.seq_item_export);
        end
    endfunction

endclass

`endif
