//=============================================================
// FetchStage_test.sv
//
// Non-parameterized test wrapper classes (project convention --
// see LsbClear block: parameterized +UVM_TESTNAME wrappers were
// previously found to break test selection).
//
// UPDATE 2026-08-18: added FetchStage_freeze_test to cover the RTL
// change that wires pc_freeze directly into InstructionFetchUnit
// (previously it only reached Pc.v). See FetchStage_freeze_seq in
// FetchStage_seq.sv and the SB_FREEZE_NEW_FETCH check in
// FetchStage_scoreboard.sv for details.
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
    FetchStage_redirect_buffer_full_seq fseq;
    phase.raise_objection(this);
    for (int i = 0; i < 4; i++) begin
      rseq = FetchStage_redirect_seq::type_id::create($sformatf("rseq_%0d", i));
      rseq.randomize() with { redirect_kind == local::i; };
      rseq.start(env.agent.sequencer);
    end
    bseq = FetchStage_pc_rollover_seq::type_id::create("bseq");
    bseq.start(env.agent.sequencer);
    fseq = FetchStage_redirect_buffer_full_seq::type_id::create("fseq");
    fseq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask
endclass : FetchStage_redirect_test

class FetchStage_redirect_buf_full_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_redirect_buf_full_test)
  function new(string name = "FetchStage_redirect_buf_full_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  task run_phase(uvm_phase phase);
    FetchStage_redirect_buf_full_seq rseq;
    phase.raise_objection(this);
    for (int i = 0; i < 4; i++) begin
      rseq = FetchStage_redirect_buf_full_seq::type_id::create($sformatf("rseq_%0d", i));
      rseq.randomize() with { redirect_kind == local::i; };
      rseq.start(env.agent.sequencer);
    end
    phase.drop_objection(this);
  endtask
endclass : FetchStage_redirect_buf_full_test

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
    FetchStage_flush_phase_sweep_seq sweep_seq;
    phase.raise_objection(this);
    for (int i = 0; i < 6; i++) begin
      seq = FetchStage_flush_seq::type_id::create("seq");
      if (i == 0)
        seq.randomize() with { pre_fill_cycles == 28; };
      else
        seq.randomize();
      seq.start(env.agent.sequencer);
    end
    sweep_seq = FetchStage_flush_phase_sweep_seq::type_id::create("sweep_seq");
    sweep_seq.start(env.agent.sequencer);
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
    FetchStage_fault_timing_sweep_seq sweep_seq;
    phase.raise_objection(this);
    for (int i = 0; i < 4; i++) begin
      seq = FetchStage_fault_seq::type_id::create("seq");
      seq.randomize();
      seq.start(env.agent.sequencer);
    end
    sweep_seq = FetchStage_fault_timing_sweep_seq::type_id::create("sweep_seq");
    sweep_seq.start(env.agent.sequencer);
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


//-------------------------------------------------------------
// TC-IF-illegal-state -- force the unused 2'b11 state encoding
// (InstructionFetchUnit.v's default: recovery case, A09) via
// uvm_hdl_force, timed to land during IDLE right after reset so
// no AXI transaction is outstanding to disrupt.
//-------------------------------------------------------------
class FetchStage_illegal_state_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_illegal_state_test)
  function new(string name = "FetchStage_illegal_state_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  task run_phase(uvm_phase phase);
    FetchStage_base_seq seq;
    string path;
    bit [1:0] illegal_val;
    phase.raise_objection(this);
    path = "FetchStage_tb_top.dut.u_inst_fetch.state";
    illegal_val = 2'b11;
    // reset deasserts at t=45ns (5 clk cycles); wait til the DUT
    // has settled into IDLE post-reset, then force before it can
    // naturally transition to ADDR.
    #46;
    void'(uvm_hdl_force(path, illegal_val));
    #20;
    void'(uvm_hdl_release(path));
    seq = FetchStage_base_seq::type_id::create("seq");
    seq.num_items = 20;
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask
endclass : FetchStage_illegal_state_test

//-------------------------------------------------------------
// Category J: AXI slave protocol-violation robustness.
//
// Two distinct mechanisms are used here:
//  - spurious_arready / spurious_rvalid: driven DIRECTLY via the
//    driver's sticky pending_* flags (env.agent.driver.pending_*),
//    NOT through sequence items. These need single-cycle timing
//    precision that races against the driver's per-cycle item
//    handoff if routed through the item stream -- see
//    FetchStage_driver.sv header note for the full explanation.
//  - non-standard RRESP fault codes (2'b01/2'b11): driven through
//    FetchStage_axi_protocol_viol_seq as normal item fields, since
//    that value is sampled at a non-racy point.
//
// Closes InstructionFetchUnit condition-coverage gaps:
//   line 95  (axi_arvalid && axi_arready) bin {0,1}
//   line 108/149 (axi_rvalid && axi_rready) bin {1,0}
// and the axi_rresp[0] toggle gap.
//-------------------------------------------------------------
class FetchStage_axi_protocol_viol_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_axi_protocol_viol_test)

  function new(string name = "FetchStage_axi_protocol_viol_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_base_seq            bg_seq;
    FetchStage_axi_protocol_viol_seq viol_seq;

    phase.raise_objection(this);

    // Let a few base cycles run so we're settled post-reset before
    // arming any injection.
    bg_seq = FetchStage_base_seq::type_id::create("bg_seq");
    bg_seq.num_items = 3;
    bg_seq.start(env.agent.sequencer);

    // Arm spurious-arready: responder will grant AR-ready on the
    // next cycle it observes arvalid still low (structurally, that
    // is the IDLE cycle before the next fetch's AR is issued).
    env.agent.driver.pending_spurious_arready = 1;
    bg_seq = FetchStage_base_seq::type_id::create("bg_seq");
    bg_seq.num_items = 5;
    bg_seq.start(env.agent.sequencer);

    // Arm spurious-rvalid: responder will assert RVALID one cycle
    // before granting ARREADY on the next transaction it services.
    env.agent.driver.pending_spurious_rvalid = 1;
    bg_seq = FetchStage_base_seq::type_id::create("bg_seq");
    bg_seq.num_items = 5;
    bg_seq.start(env.agent.sequencer);

    // Non-standard RRESP fault codes (item-based, non-racy).
    viol_seq = FetchStage_axi_protocol_viol_seq::type_id::create("viol_seq");
    viol_seq.start(env.agent.sequencer);

    // Trailing recovery cycles.
    bg_seq = FetchStage_base_seq::type_id::create("bg_seq");
    bg_seq.num_items = 5;
    bg_seq.start(env.agent.sequencer);

    phase.drop_objection(this);
  endtask
endclass : FetchStage_axi_protocol_viol_test

//-------------------------------------------------------------
// Category K (added 2026-08-18): pc_freeze now reaching
// InstructionFetchUnit directly. Covers freeze asserted while the
// IFU is idle, and while a fetch is already in flight.
//-------------------------------------------------------------
class FetchStage_freeze_test extends FetchStage_base_test;
  `uvm_component_utils(FetchStage_freeze_test)

  function new(string name = "FetchStage_freeze_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    FetchStage_freeze_seq seq;
    phase.raise_objection(this);

    seq = FetchStage_freeze_seq::type_id::create("seq");
    seq.randomize() with { assert_during_inflight == 0; };
    seq.start(env.agent.sequencer);

    seq = FetchStage_freeze_seq::type_id::create("seq");
    seq.randomize() with { assert_during_inflight == 1; };
    seq.start(env.agent.sequencer);

    phase.drop_objection(this);
  endtask
endclass : FetchStage_freeze_test

`endif
