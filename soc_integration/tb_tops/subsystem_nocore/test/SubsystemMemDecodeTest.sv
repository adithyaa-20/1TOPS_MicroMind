`ifndef SUBSYSTEMMEMDECODETEST_INCLUDED_
`define SUBSYSTEMMEMDECODETEST_INCLUDED_

class SubsystemMemDecodeTest extends MasterVIPSlaveIPBaseTest;
  `uvm_component_utils(SubsystemMemDecodeTest)

  function new(string name = "SubsystemMemDecodeTest", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
  endfunction : build_phase

  virtual task run_phase(uvm_phase phase);
    SubsystemMemDecodeSeq seq;
    phase.raise_objection(this);
    seq = SubsystemMemDecodeSeq::type_id::create("seq");
    fork
      seq.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
      begin #5ms; `uvm_fatal("TP_TMO", "watchdog: decode sequence did not finish") end
    join_any
    disable fork;
    if (seq.n_fail != 0)
      `uvm_error("TP_FAIL", $sformatf("%0d check(s) failed", seq.n_fail))
    phase.drop_objection(this);
  endtask : run_phase

endclass : SubsystemMemDecodeTest

`endif
