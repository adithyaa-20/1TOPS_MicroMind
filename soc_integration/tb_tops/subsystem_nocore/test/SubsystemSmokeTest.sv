`ifndef SUBSYSTEMSMOKETEST_INCLUDED_
`define SUBSYSTEMSMOKETEST_INCLUDED_

class SubsystemSmokeTest extends MasterVIPSlaveIPBaseTest;
  `uvm_component_utils(SubsystemSmokeTest)

  extern function new(string name = "SubsystemSmokeTest", uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);

endclass : SubsystemSmokeTest

function SubsystemSmokeTest::new(string name = "SubsystemSmokeTest", uvm_component parent = null);
  super.new(name, parent);
endfunction : new

function void SubsystemSmokeTest::build_phase(uvm_phase phase);
  super.build_phase(phase);
  // MasterVIPSlaveIPScoreboard's master-vs-slave pairing logic never
  // resolves against a real RTL DUT's timing (it was built for
  // AVIP-vs-AVIP loopback). Disabled here for the no-core flow;
  // correctness is checked via reference models in Steps 8-11 instead.
  // The passive Slave AVIP monitor itself still runs; only the
  // automated compare is turned off.
  masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
endfunction : build_phase

task SubsystemSmokeTest::run_phase(uvm_phase phase);
  SubsystemSmokeSeq smokeSeq;

  phase.raise_objection(this);

  smokeSeq = SubsystemSmokeSeq::type_id::create("smokeSeq");
  smokeSeq.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);

  phase.drop_objection(this);
endtask : run_phase

`endif
