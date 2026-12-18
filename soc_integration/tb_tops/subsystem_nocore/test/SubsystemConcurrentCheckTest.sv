`ifndef SUBSYSTEMCONCURRENTCHECKTEST_INCLUDED_
`define SUBSYSTEMCONCURRENTCHECKTEST_INCLUDED_

class SubsystemConcurrentCheckTest extends MasterVIPSlaveIPBaseTest;
  `uvm_component_utils(SubsystemConcurrentCheckTest)

  extern function new(string name = "SubsystemConcurrentCheckTest", uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);
endclass : SubsystemConcurrentCheckTest

function SubsystemConcurrentCheckTest::new(string name = "SubsystemConcurrentCheckTest", uvm_component parent = null);
  super.new(name, parent);
endfunction : new

function void SubsystemConcurrentCheckTest::build_phase(uvm_phase phase);
  super.build_phase(phase);
  masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
endfunction : build_phase

task SubsystemConcurrentCheckTest::run_phase(uvm_phase phase);
  SubsystemConcurrentCheckSeq ccSeq;
  phase.raise_objection(this);
  ccSeq = SubsystemConcurrentCheckSeq::type_id::create("ccSeq");
  ccSeq.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
  phase.drop_objection(this);
endtask : run_phase

`endif
