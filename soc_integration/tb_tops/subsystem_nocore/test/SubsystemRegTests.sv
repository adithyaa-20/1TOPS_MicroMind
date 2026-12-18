`ifndef SUBSYSTEMREGTESTS_INCLUDED_
`define SUBSYSTEMREGTESTS_INCLUDED_

class SubsystemRegBaseTest extends MasterVIPSlaveIPBaseTest;
  `uvm_component_utils(SubsystemRegBaseTest)
  SubsystemFieldCoverage fcov;

  function new(string name = "SubsystemRegBaseTest", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    masterVIPSlaveIPEnvConfig.hasScoreboard = 0;  // same as SubsystemSmokeTest
    fcov = SubsystemFieldCoverage::type_id::create("fcov", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    masterVIPSlaveIPEnv.axi4LiteMasterEnv.axi4LiteMasterEnvWriteResponseAnalysisPort.connect(fcov.wrImp);
    masterVIPSlaveIPEnv.axi4LiteMasterEnv.axi4LiteMasterEnvReadDataAnalysisPort.connect(fcov.rdImp);
  endfunction

  virtual task run_seqs();
  endtask

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    #5us;
    run_seqs();
    #1us;
    phase.drop_objection(this);
  endtask
endclass : SubsystemRegBaseTest

class SubsystemRegisterAccessTest extends SubsystemRegBaseTest;
  `uvm_component_utils(SubsystemRegisterAccessTest)
  function new(string name = "SubsystemRegisterAccessTest", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  task run_seqs();
    SubsystemRegisterAccessSeq s = SubsystemRegisterAccessSeq::type_id::create("regSeq");
    s.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
  endtask
endclass : SubsystemRegisterAccessTest

class SubsystemFieldSweepTest extends SubsystemRegBaseTest;
  `uvm_component_utils(SubsystemFieldSweepTest)
  function new(string name = "SubsystemFieldSweepTest", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  task run_seqs();
    SubsystemFieldSweepSeq s = SubsystemFieldSweepSeq::type_id::create("sweepSeq");
    s.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
  endtask
endclass : SubsystemFieldSweepTest

class SubsystemUseCaseTest extends SubsystemRegBaseTest;
  `uvm_component_utils(SubsystemUseCaseTest)
  function new(string name = "SubsystemUseCaseTest", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  task run_seqs();
    SubsystemUseCaseSeq s = SubsystemUseCaseSeq::type_id::create("ucSeq");
    s.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
  endtask
endclass : SubsystemUseCaseTest

// all three in one run: 6.2, then 6.3 sweep, then 6.4
class SubsystemG6Test extends SubsystemRegBaseTest;
  `uvm_component_utils(SubsystemG6Test)
  function new(string name = "SubsystemG6Test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  task run_seqs();
    SubsystemRegisterAccessSeq a = SubsystemRegisterAccessSeq::type_id::create("regSeq");
    SubsystemFieldSweepSeq     b = SubsystemFieldSweepSeq::type_id::create("sweepSeq");
    SubsystemUseCaseSeq        c = SubsystemUseCaseSeq::type_id::create("ucSeq");
    a.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
    b.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
    c.start(masterVIPSlaveIPEnv.masterVIPSlaveIPVirtualSequencer);
  endtask
endclass : SubsystemG6Test

`endif
