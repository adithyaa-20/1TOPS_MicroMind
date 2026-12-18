`ifndef BRIDGEBACKPRESSURETEST_INCLUDED_
`define BRIDGEBACKPRESSURETEST_INCLUDED_

class BridgeBackpressureTest extends MasterVIPSlaveIPBaseTest;
  `uvm_component_utils(BridgeBackpressureTest)

  extern function new(string name = "BridgeBackpressureTest",
                     uvm_component parent = null);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);

endclass : BridgeBackpressureTest

function BridgeBackpressureTest::new(string name = "BridgeBackpressureTest",
                                    uvm_component parent = null);
  super.new(name, parent);
endfunction : new

function void BridgeBackpressureTest::build_phase(uvm_phase phase);
  super.build_phase(phase);

  masterVIPSlaveIPEnvConfig.hasScoreboard = 0;
endfunction : build_phase

task BridgeBackpressureTest::run_phase(uvm_phase phase);
  BridgeBackpressureSeq backpressureSeq;

  phase.raise_objection(this);

  backpressureSeq = BridgeBackpressureSeq::type_id::create("backpressureSeq");

  backpressureSeq.start(
    masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer
  );

  phase.drop_objection(this);
endtask : run_phase

`endif
