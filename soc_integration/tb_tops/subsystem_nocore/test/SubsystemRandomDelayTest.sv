`ifndef SUBSYSTEMRANDOMDELAYTEST_INCLUDED_
`define SUBSYSTEMRANDOMDELAYTEST_INCLUDED_

class SubsystemRandomDelayTest extends MasterVIPSlaveIPBaseTest;
  `uvm_component_utils(SubsystemRandomDelayTest)

  extern function new(string name = "SubsystemRandomDelayTest", uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);
endclass : SubsystemRandomDelayTest

function SubsystemRandomDelayTest::new(string name = "SubsystemRandomDelayTest", uvm_component parent = null);
  super.new(name, parent);
endfunction : new

function void SubsystemRandomDelayTest::build_phase(uvm_phase phase);
  super.build_phase(phase);
  masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
endfunction : build_phase

task SubsystemRandomDelayTest::run_phase(uvm_phase phase);
  SubsystemRandomDelaySeq dlySeq;
  phase.raise_objection(this);
  dlySeq = SubsystemRandomDelaySeq::type_id::create("dlySeq");
  dlySeq.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
  phase.drop_objection(this);
endtask : run_phase

`endif
