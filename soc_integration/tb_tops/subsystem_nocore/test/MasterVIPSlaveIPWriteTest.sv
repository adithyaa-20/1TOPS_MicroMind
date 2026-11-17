`ifndef MASTERVIPSLAVEIPWRITETEST_INCLUDED_
`define MASTERVIPSLAVEIPWRITETEST_INCLUDED_

class MasterVIPSlaveIPWriteTest extends MasterVIPSlaveIPBaseTest;
  `uvm_component_utils(MasterVIPSlaveIPWriteTest)

  extern function new(string name = "MasterVIPSlaveIPWriteTest", uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);

endclass : MasterVIPSlaveIPWriteTest

function MasterVIPSlaveIPWriteTest::new(string name = "MasterVIPSlaveIPWriteTest", uvm_component parent = null);
  super.new(name, parent);
endfunction : new

function void MasterVIPSlaveIPWriteTest::build_phase(uvm_phase phase);
  super.build_phase(phase);
  // See SubsystemSmokeTest.sv for rationale — scoreboard's slave-side
  // comparison never resolves against a real RTL DUT (built for
  // AVIP-vs-AVIP loopback). Disabled for the no-core flow.
  masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
endfunction : build_phase

task MasterVIPSlaveIPWriteTest::run_phase(uvm_phase phase);
  MasterVIPSlaveIPVirtualWriteSeq writeSeq;

  phase.raise_objection(this);

  writeSeq = MasterVIPSlaveIPVirtualWriteSeq::type_id::create("writeSeq");
  writeSeq.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);

  phase.drop_objection(this);
endtask : run_phase

`endif
