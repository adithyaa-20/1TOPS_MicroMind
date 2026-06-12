`ifndef RESULTMUX_AGENT_SV
`define RESULTMUX_AGENT_SV

class ResultMux_agent extends uvm_agent;
    `uvm_component_utils(ResultMux_agent)

    ResultMux_driver    driver;
    ResultMux_monitor   monitor;
    ResultMux_sequencer sequencer;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        driver    = ResultMux_driver::type_id::create("driver", this);
        monitor   = ResultMux_monitor::type_id::create("monitor", this);
        sequencer = ResultMux_sequencer::type_id::create("sequencer", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
endclass

`endif
