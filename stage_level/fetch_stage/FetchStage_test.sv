//=============================================================
// FetchStage_test.sv
//
// Non-parameterized test wrapper classes (project convention --
// see LsbClear block: parameterized +UVM_TESTNAME wrappers were
// previously found to break test selection).
//=============================================================
`ifndef FETCHSTAGE_TEST_SV
`define FETCHSTAGE_TEST_SV

class FetchStage_base_test extends uvm_test;
  `uvm_component_utils(FetchStage_base_test)

  FetchStage_env env;

  function new(string name = "FetchStage_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = FetchStage_env::type_id::create("env", this);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    uvm_top.print_topology();
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_base_seq seq;
    phase.raise_objection(this);
    seq = FetchStage_base_seq::type_id::create("seq");
    seq.num_items = 20;
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask
endclass : FetchStage_base_test

//-------------------------------------------------------------
// Category A/B: redirect + PC+4 sanity
//-------------------------------------------------------------
class FetchStage_redirect_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_redirect_test)

  function new(string name = "FetchStage_redirect_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_redirect_seq rseq;
    FetchStage_pc_rollover_seq bseq;
    phase.raise_objection(this);
    for (int i = 0; i < 4; i++) begin
      rseq = FetchStage_redirect_seq::type_id::create($sformatf("rseq_%0d", i));
      rseq.randomize() with { redirect_kind == local::i; };
      rseq.start(env.agent.sequencer);
    end
    bseq = FetchStage_pc_rollover_seq::type_id::create("bseq");
    bseq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask
endclass : FetchStage_redirect_test

//-------------------------------------------------------------
// Category C: fetch latency / access patterns
//-------------------------------------------------------------
class FetchStage_fetch_latency_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_fetch_latency_test)

  function new(string name = "FetchStage_fetch_latency_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_fetch_latency_seq seq;
    phase.raise_objection(this);
    repeat (5) begin
      seq = FetchStage_fetch_latency_seq::type_id::create("seq");
      seq.randomize();
      seq.start(env.agent.sequencer);
    end
    phase.drop_objection(this);
  endtask
endclass : FetchStage_fetch_latency_test

//-------------------------------------------------------------
// Category D: buffer fill/drain
//-------------------------------------------------------------
class FetchStage_buffer_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_buffer_test)

  function new(string name = "FetchStage_buffer_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_buffer_fill_drain_seq seq;
    phase.raise_objection(this);
    seq = FetchStage_buffer_fill_drain_seq::type_id::create("seq");
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask
endclass : FetchStage_buffer_test

//-------------------------------------------------------------
// Category E: flush scenarios
//-------------------------------------------------------------
class FetchStage_flush_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_flush_test)

  function new(string name = "FetchStage_flush_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_flush_seq seq;
    phase.raise_objection(this);
    repeat (6) begin
      seq = FetchStage_flush_seq::type_id::create("seq");
      seq.randomize();
      seq.start(env.agent.sequencer);
    end
    phase.drop_objection(this);
  endtask
endclass : FetchStage_flush_test

//-------------------------------------------------------------
// Category F: stall scenarios
//-------------------------------------------------------------
class FetchStage_stall_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_stall_test)

  function new(string name = "FetchStage_stall_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_stall_seq seq;
    phase.raise_objection(this);
    repeat (4) begin
      seq = FetchStage_stall_seq::type_id::create("seq");
      seq.randomize();
      seq.start(env.agent.sequencer);
    end
    phase.drop_objection(this);
  endtask
endclass : FetchStage_stall_test

//-------------------------------------------------------------
// Category G: access-fault propagation
//-------------------------------------------------------------
class FetchStage_fault_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_fault_test)

  function new(string name = "FetchStage_fault_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_fault_seq seq;
    phase.raise_objection(this);
    repeat (4) begin
      seq = FetchStage_fault_seq::type_id::create("seq");
      seq.randomize();
      seq.start(env.agent.sequencer);
    end
    phase.drop_objection(this);
  endtask
endclass : FetchStage_fault_test

//-------------------------------------------------------------
// Category H: combined stress / long regression
//-------------------------------------------------------------
class FetchStage_stress_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_stress_test)

  function new(string name = "FetchStage_stress_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_stress_seq seq;
    phase.raise_objection(this);
    seq = FetchStage_stress_seq::type_id::create("seq");
    seq.num_items = 500;
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask
endclass : FetchStage_stress_test

//-------------------------------------------------------------
// Category I: reset mid-stream / reset recovery (TC-IF-046/047).
// Reset itself is asserted from FetchStage_tb_top.sv's initial
// reset block partway through this sequence's run -- see tb_top
// RESET_MID_TEST plusarg.
//-------------------------------------------------------------
class FetchStage_reset_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_reset_test)

  function new(string name = "FetchStage_reset_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_base_seq seq;
    phase.raise_objection(this);
    seq = FetchStage_base_seq::type_id::create("seq");
    seq.num_items = 30;
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask
endclass : FetchStage_reset_test

`endif
