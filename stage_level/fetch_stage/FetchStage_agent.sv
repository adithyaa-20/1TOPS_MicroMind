//=============================================================
// FetchStage_agent.sv
//
// Per test plan Section 3, only ONE agent exists at stage level
// and it is UVM_ACTIVE: the PC Mux/Register agent, which is also
// the AXI4-Lite memory responder (see FetchStage_driver.sv). The
// other four blocks (PC+4 Adder, Instruction Fetch, Prefetch
// Buffer, IF/ID Register) have no independent stimulus interface
// left at this level -- they are exercised purely as a consequence
// of this agent's drive, and are observed only through
// FetchStage_monitor.sv. This is why there is a single agent here
// rather than five block-level agents reinstantiated.
//=============================================================
`ifndef FETCHSTAGE_AGENT_SV
`define FETCHSTAGE_AGENT_SV

class FetchStage_agent extends uvm_agent;

  `uvm_component_utils(FetchStage_agent)

  FetchStage_driver    driver;
  FetchStage_sequencer sequencer;
  FetchStage_monitor   monitor;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    monitor = FetchStage_monitor::type_id::create("monitor", this);
    if (get_is_active() == UVM_ACTIVE) begin
      driver    = FetchStage_driver::type_id::create("driver", this);
      sequencer = FetchStage_sequencer::type_id::create("sequencer", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (get_is_active() == UVM_ACTIVE)
      driver.seq_item_port.connect(sequencer.seq_item_export);
  endfunction

endclass : FetchStage_agent

`endif
