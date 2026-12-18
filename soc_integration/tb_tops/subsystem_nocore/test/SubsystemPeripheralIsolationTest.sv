`ifndef SUBSYSTEMPERIPHERALISOLATIONTEST_INCLUDED_
`define SUBSYSTEMPERIPHERALISOLATIONTEST_INCLUDED_

// P1 test: 6.5 / 6.2.6 / 6.8.10 peripheral isolation. Same structure as SubsystemSmokeTest / SubsystemMemMapTest.
//   run:  ./simv +UVM_TESTNAME=SubsystemPeripheralIsolationTest +UVM_VERBOSITY=UVM_MEDIUM -l run_peripheralisolation.log
//   +TP_STRICT  turns every SKIPPED check into a failure (use it for sign-off runs)
class SubsystemPeripheralIsolationTest extends MasterVIPSlaveIPBaseTest;
  `uvm_component_utils(SubsystemPeripheralIsolationTest)

  function new(string name = "SubsystemPeripheralIsolationTest", uvm_component parent = null);
    super.new(name, parent);
  endfunction : new

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // same as SubsystemSmokeTest: the AVIP-vs-AVIP scoreboard cannot pair against the RTL DUT; checks are inside the sequence
    masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
  endfunction : build_phase

  virtual task run_phase(uvm_phase phase);
    SubsystemPeripheralIsolationSeq seq;
    phase.raise_objection(this);
    seq = SubsystemPeripheralIsolationSeq::type_id::create("seq");
    fork
      seq.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
      begin #5ms; `uvm_fatal("TP_TMO", "watchdog: sequence did not finish within 5 ms") end
    join_any
    disable fork;
    if (seq.n_fail != 0)
      `uvm_error("TP_FAIL", $sformatf("%0d check(s) failed", seq.n_fail))
    if ($test$plusargs("TP_STRICT") && seq.n_skip != 0)
      `uvm_error("TP_STRICT", $sformatf("%0d check(s) skipped (not verified) and +TP_STRICT is set", seq.n_skip))
    phase.drop_objection(this);
  endtask : run_phase

endclass : SubsystemPeripheralIsolationTest

`endif

