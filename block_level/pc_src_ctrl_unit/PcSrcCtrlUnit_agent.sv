`ifndef PCSRCCTRLUNIT_AGENT_SV
`define PCSRCCTRLUNIT_AGENT_SV

class PcSrcCtrlUnit_agent extends uvm_agent;
    `uvm_component_utils(PcSrcCtrlUnit_agent)

    PcSrcCtrlUnit_driver     driver;
    PcSrcCtrlUnit_monitor    monitor;
    PcSrcCtrlUnit_sequencer  sequencer;

    uvm_analysis_port #(PcSrcCtrlUnit_seq_item) ap;

    function new(string name = "PcSrcCtrlUnit_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap      = new("ap", this);
        monitor = PcSrcCtrlUnit_monitor::type_id::create("monitor", this);
        if (get_is_active() == UVM_ACTIVE) begin
            driver    = PcSrcCtrlUnit_driver::type_id::create("driver", this);
            sequencer = PcSrcCtrlUnit_sequencer::type_id::create("sequencer", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        monitor.ap.connect(ap);
        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass

`endif
