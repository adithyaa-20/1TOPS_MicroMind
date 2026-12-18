`ifndef SUBSYSTEMIRQNATIVETEST_INCLUDED_
`define SUBSYSTEMIRQNATIVETEST_INCLUDED_

class SubsystemIrqNativeTest extends MasterVIPSlaveIPBaseTest;
  `uvm_component_utils(SubsystemIrqNativeTest)

  function new(string name = "SubsystemIrqNativeTest", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
  endfunction : build_phase

  virtual task run_phase(uvm_phase phase);
    SubsystemIrqNativeSeq seq;
    phase.raise_objection(this);
    seq = SubsystemIrqNativeSeq::type_id::create("seq");
    fork
      seq.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
      begin #50ms; `uvm_fatal("TP_TMO", "watchdog: interrupt sequence did not finish") end
    join_any
    disable fork;
    if (seq.n_fail != 0)
      `uvm_error("TP_FAIL", $sformatf("%0d check(s) failed", seq.n_fail))
    phase.drop_objection(this);
  endtask : run_phase

endclass : SubsystemIrqNativeTest

`endif
