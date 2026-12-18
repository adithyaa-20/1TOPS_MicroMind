`ifndef SUBSYSTEMSTRESSTEST_INCLUDED_
`define SUBSYSTEMSTRESSTEST_INCLUDED_

// 6.8 test.  run: ./simv_bp +UVM_TESTNAME=SubsystemStressTest +STRESS_N=10000
class SubsystemStressTest extends MasterVIPSlaveIPBaseTest;
  `uvm_component_utils(SubsystemStressTest)

  function new(string name = "SubsystemStressTest", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    masterVIPSlaveIPEnvConfig.hasScoreboard = 0;   // checks are inside the sequence
  endfunction : build_phase

  virtual task run_phase(uvm_phase phase);
    SubsystemStressSeq seq;
    phase.raise_objection(this);
    seq = SubsystemStressSeq::type_id::create("seq");
    fork
      seq.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
      begin #200ms; `uvm_fatal("TP_TMO", "watchdog: stress sequence did not finish within 200 ms") end
    join_any
    disable fork;
    if (seq.n_fail != 0)
      `uvm_error("TP_FAIL", $sformatf("%0d check(s) failed", seq.n_fail))
    phase.drop_objection(this);
  endtask : run_phase

endclass : SubsystemStressTest

`endif
