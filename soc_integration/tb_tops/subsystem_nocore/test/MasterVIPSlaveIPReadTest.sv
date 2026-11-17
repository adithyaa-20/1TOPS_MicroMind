`ifndef MASTERVIPSLAVEIPREADTEST_INCLUDED_
`define MASTERVIPSLAVEIPREADTEST_INCLUDED_

class MasterVIPSlaveIPReadTest extends MasterVIPSlaveIPBaseTest;
  `uvm_component_utils(MasterVIPSlaveIPReadTest)

  extern function new(string name = "MasterVIPSlaveIPReadTest", uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);

endclass : MasterVIPSlaveIPReadTest

function MasterVIPSlaveIPReadTest::new(string name = "MasterVIPSlaveIPReadTest", uvm_component parent = null);
  super.new(name, parent);
endfunction : new

function void MasterVIPSlaveIPReadTest::build_phase(uvm_phase phase);
  super.build_phase(phase);
  // See SubsystemSmokeTest.sv for rationale — scoreboard's slave-side
  // comparison never resolves against a real RTL DUT (built for
  // AVIP-vs-AVIP loopback). Disabled for the no-core flow.
  masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
endfunction : build_phase

task MasterVIPSlaveIPReadTest::run_phase(uvm_phase phase);
  MasterVIPSlaveIPVirtualReadSeq readSeq;

  phase.raise_objection(this);

  readSeq = MasterVIPSlaveIPVirtualReadSeq::type_id::create("readSeq");
  readSeq.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);

  phase.drop_objection(this);
endtask : run_phase

`endif
