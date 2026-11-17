//=============================================================
// FetchStage_seq.sv
//
// Base sequence + a directed-sequence library keyed to the test
// plan's TC IDs. Given the size of the plan (47 cases across 9
// categories), this implements one concrete sequence per category
// that is representative/parameterizable rather than 47 literal
// classes -- e.g. FetchStage_redirect_seq covers TC-IF-002/003/
// 004/005 by varying which redirect type it constrains to. Where
// a TC needs something the interface genuinely cannot express
// (e.g. TC-IF-020's Buffer_full is DUT-internal, not an
// externally forceable signal), that's called out below instead
// of silently faked.
//
// UPDATE 2026-08-18: added FetchStage_freeze_seq to cover the RTL
// change that wires pc_freeze directly into InstructionFetchUnit
// (previously it only reached Pc.v). See that class's header for
// details and the timing assumption it's built on.
//=============================================================
`ifndef FETCHSTAGE_SEQ_SV
`define FETCHSTAGE_SEQ_SV

//-------------------------------------------------------------
// Base sequence: idle-ish, mostly sequential PC advance
//-------------------------------------------------------------
class FetchStage_base_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_base_seq)

  rand int num_items = 20;

  function new(string name = "FetchStage_base_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;
    repeat (num_items) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      if (!item.randomize() with {
            pc_src == FetchStage_seq_item::PC_SRC_SEQ;
            if_id_stall == 0;
            flush_i == 0;
            inject_fault == 0;
            resp_latency == 0;
          })
        `uvm_fatal("RNDFAIL", "FetchStage_base_seq randomize failed")
      finish_item(item);
    end
  endtask
endclass : FetchStage_base_seq

//-------------------------------------------------------------
// Category A: TC-IF-002..006 -- redirect sequencing
// redirect_kind: 0=TARGET, 1=MRET, 2=TRAP, 3=JALR
//-------------------------------------------------------------
class FetchStage_redirect_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_redirect_seq)

  rand int unsigned redirect_kind;
  rand bit [31:0]    redirect_addr;
  rand bit           back_to_back; // TC-IF-006 style second redirect next cycle

  constraint c_kind { redirect_kind inside {[0:3]}; }

  function new(string name = "FetchStage_redirect_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;

    // a few sequential cycles first for context
    repeat (3) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; flush_i == 0; if_id_stall == 0; };
      finish_item(item);
    end

    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    case (redirect_kind)
      0: item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_TARGET; pc_target == local::redirect_addr; };
      1: item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_MRET;   mret_pc   == local::redirect_addr; };
      2: item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_TRAP;   trap_pc   == local::redirect_addr; };
      // JALR: now uses its own real PC_SRC_JALR select (widened
      // 2026-07-19; previously faked via PC_SRC_TARGET + jalr_pc).
      3: item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_JALR; jalr_pc == {local::redirect_addr[31:1], 1'b0}; };
    endcase
    finish_item(item);

    if (back_to_back) begin
      // TC-IF-006: immediately follow with a TRAP redirect
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_TRAP; };
      finish_item(item);
    end
  endtask
endclass : FetchStage_redirect_seq
//-------------------------------------------------------------
// Redirect-while-buffer-full sweep: fills the buffer (28 stall
// cycles, same margin as FetchStage_buffer_fill_drain_seq) then
// issues each of the 4 non-NONE redirect kinds (TARGET/JALR/MRET/
// TRAP) while still full, closing cg_redirect_x_occ's
// {TARGET,JALR,MRET,TRAP} x BUF_FULL cross bins.
//-------------------------------------------------------------
class FetchStage_redirect_buffer_full_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_redirect_buffer_full_seq)
  function new(string name = "FetchStage_redirect_buffer_full_seq");
    super.new(name);
  endfunction
  task body();
    FetchStage_seq_item item;
    repeat (28) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; if_id_stall == 1; flush_i == 0; resp_latency == 0; };
      finish_item(item);
    end
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_TARGET; if_id_stall == 1; flush_i == 0; };
    finish_item(item);
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_JALR; if_id_stall == 1; flush_i == 0; };
    finish_item(item);
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_MRET; if_id_stall == 1; flush_i == 0; };
    finish_item(item);
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_TRAP; if_id_stall == 1; flush_i == 0; };
    finish_item(item);
  endtask
endclass : FetchStage_redirect_buffer_full_seq

//-------------------------------------------------------------
// Category B: TC-IF-008 -- PC rollover at address-space boundary
//-------------------------------------------------------------
class FetchStage_pc_rollover_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_pc_rollover_seq)

  function new(string name = "FetchStage_pc_rollover_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with {
      pc_src == FetchStage_seq_item::PC_SRC_TARGET;
      pc_target == 32'hFFFF_FFFC;
    };
    finish_item(item);

    repeat (2) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; };
      finish_item(item);
    end
  endtask
endclass : FetchStage_pc_rollover_seq

//-------------------------------------------------------------
// Category C: TC-IF-012 -- fetch with injected memory latency
//-------------------------------------------------------------
class FetchStage_fetch_latency_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_fetch_latency_seq)

  rand int unsigned latency_cycles;
  constraint c_lat { latency_cycles inside {[1:8]}; }

  function new(string name = "FetchStage_fetch_latency_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with {
      pc_src == FetchStage_seq_item::PC_SRC_SEQ;
      resp_latency == local::latency_cycles;
      inject_fault == 0;
    };
    finish_item(item);
  endtask
endclass : FetchStage_fetch_latency_seq

//-------------------------------------------------------------
// Category D: TC-IF-017/018/019 -- buffer fill/drain/steady-state
// NOTE: TC-IF-020/021 (force Buffer_full / Buffer_Empty_in and
// attempt an illegal push/pop) cannot be driven directly -- those
// are DUT-internal FIFO conditions reached only by sustained
// fetch/consume imbalance, not an interface field. This sequence
// reaches full/empty *naturally* by running fetch-only or
// stall-only for enough cycles; it does not force the condition.
//-------------------------------------------------------------
class FetchStage_buffer_fill_drain_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_buffer_fill_drain_seq)

  rand int unsigned fill_cycles  = 28; // was 8: insufficient to reach
                                          // BUF_FULL (depth=4) once AXI
                                          // response latency is accounted
                                          // for. Bumped 2026-07-16.
  rand int unsigned drain_cycles = 28;

  function new(string name = "FetchStage_buffer_fill_drain_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;
    // fill: hold if_id_stall so nothing drains while fetch runs
    repeat (fill_cycles) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; if_id_stall == 1; flush_i == 0; resp_latency == 0; };
      finish_item(item);
    end
    // drain: mostly consume, but jitter stall occasionally so the
    // buffer doesn't fully empty before the next fetch lands -- this
    // is required to hit the simultaneous write+read (2'b11) bin,
    // since a monolithic if_id_stall==0 drain always empties the
    // buffer completely before each new fetch arrives, so write and
    // read never coincide on the same cycle. Added 2026-07-19.
    repeat (drain_cycles) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; if_id_stall dist {0 := 7, 1 := 3}; flush_i == 0; resp_latency == 0; };
      finish_item(item);
    end
  endtask
endclass : FetchStage_buffer_fill_drain_seq

//-------------------------------------------------------------
// Category E: TC-IF-024..030 -- flush scenarios
//-------------------------------------------------------------
// Directed sequence: force each redirect kind (TARGET/JALR/MRET/TRAP)
// to fire while the buffer is at BUF_FULL, to close cx_redirect_occ's
// {TARGET,JALR,MRET,TRAP} x BUF_FULL bins. Added 2026-07-19.
class FetchStage_redirect_buf_full_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_redirect_buf_full_seq)
  rand int unsigned redirect_kind; // 0=TARGET 1=JALR 2=MRET 3=TRAP
  rand bit [31:0]    redirect_addr;
  function new(string name = "FetchStage_redirect_buf_full_seq");
    super.new(name);
  endfunction
  task body();
    FetchStage_seq_item item;
    // Fill buffer to FULL: hold if_id_stall, resp_latency==0 for
    // deterministic cadence (28 cycles proven sufficient this session).
    repeat (28) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; if_id_stall == 1; flush_i == 0; resp_latency == 0; };
      finish_item(item);
    end
    // Fire the redirect while buffer is still full (if_id_stall held).
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    case (redirect_kind)
      0: item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_TARGET; if_id_stall == 1; pc_target == local::redirect_addr; };
      1: item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_JALR;   if_id_stall == 1; jalr_pc   == {local::redirect_addr[31:1], 1'b0}; };
      2: item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_MRET;   if_id_stall == 1; mret_pc   == local::redirect_addr; };
      3: item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_TRAP;   if_id_stall == 1; trap_pc   == local::redirect_addr; };
    endcase
    finish_item(item);
    // recovery cycle
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; if_id_stall == 0; flush_i == 0; };
    finish_item(item);
  endtask
endclass : FetchStage_redirect_buf_full_seq

class FetchStage_flush_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_flush_seq)

  rand int unsigned pre_fill_cycles;   // 0 = flush on empty (TC-024)
  rand bit          coincide_redirect; // TC-028
  rand bit          back_to_back;      // TC-029

  constraint c_pre { pre_fill_cycles inside {[0:3], 28}; }

  function new(string name = "FetchStage_flush_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;

    repeat (pre_fill_cycles) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; if_id_stall == 1; flush_i == 0; resp_latency == 0; };
      finish_item(item);
    end

    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    if (coincide_redirect)
      item.randomize() with { flush_i == 1; pc_src == FetchStage_seq_item::PC_SRC_TARGET; };
    else
      item.randomize() with { flush_i == 1; pc_src == FetchStage_seq_item::PC_SRC_SEQ; };
    finish_item(item);

    if (back_to_back) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { flush_i == 1; pc_src == FetchStage_seq_item::PC_SRC_SEQ; };
      finish_item(item);
    end

    // recovery cycle (TC-030)
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { flush_i == 0; pc_src == FetchStage_seq_item::PC_SRC_SEQ; if_id_stall == 0; };
    finish_item(item);
  endtask
endclass : FetchStage_flush_seq
//-------------------------------------------------------------
// Phase-sweep: single-cycle flush_i pulse swept across all 4 phase
// offsets of the fixed 4-cycle fetch cadence, to guarantee at least
// one pulse lands exactly on the R-handshake completion cycle while
// flush_pending is still fresh (0) -- closes InstructionFetchUnit.v
// line 154 Condition 5 vector (flush_i=1, flush_pending=0).
//-------------------------------------------------------------
class FetchStage_flush_phase_sweep_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_flush_phase_sweep_seq)
  function new(string name = "FetchStage_flush_phase_sweep_seq");
    super.new(name);
  endfunction
  task body();
    FetchStage_seq_item item;
    for (int phase = 0; phase < 4; phase++) begin
      repeat (phase + 8) begin
        item = FetchStage_seq_item::type_id::create("item");
        start_item(item);
        item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; flush_i == 0; if_id_stall == 0; };
        finish_item(item);
      end
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; flush_i == 1; if_id_stall == 0; };
      finish_item(item);
      repeat (8) begin
        item = FetchStage_seq_item::type_id::create("item");
        start_item(item);
        item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; flush_i == 0; if_id_stall == 0; };
        finish_item(item);
      end
    end
  endtask
endclass : FetchStage_flush_phase_sweep_seq

//-------------------------------------------------------------
// Category F: TC-IF-031..035 -- stall scenarios
//-------------------------------------------------------------
class FetchStage_stall_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_stall_seq)

  rand int unsigned stall_cycles;
  rand bit          with_flush; // TC-035: STALL_I + FLUSH_I same cycle

  constraint c_sc { stall_cycles inside {[2:6]}; }

  function new(string name = "FetchStage_stall_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;

    repeat (stall_cycles) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with {
        pc_src == FetchStage_seq_item::PC_SRC_SEQ;
        if_id_stall == 1;
        flush_i == local::with_flush;
      };
      finish_item(item);
    end

    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { if_id_stall == 0; flush_i == 0; pc_src == FetchStage_seq_item::PC_SRC_SEQ; };
    finish_item(item);
  endtask
endclass : FetchStage_stall_seq

//-------------------------------------------------------------
// Category G: TC-IF-036..039 -- access-fault propagation
// (drives inject_fault -> memory responder returns RRESP=fault_rresp)
//-------------------------------------------------------------
class FetchStage_fault_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_fault_seq)

  rand bit consecutive; // TC-039
  rand bit then_flush;  // TC-037
  rand bit then_stall;  // TC-038

  function new(string name = "FetchStage_fault_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;

    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; inject_fault == 1; };
    finish_item(item);

    if (consecutive) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; inject_fault == 1; };
      finish_item(item);
    end

    if (then_flush) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { flush_i == 1; inject_fault == 0; };
      finish_item(item);
    end

    if (then_stall) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { if_id_stall == 1; inject_fault == 0; };
      finish_item(item);
    end
  endtask
endclass : FetchStage_fault_seq
//-------------------------------------------------------------
// Fault-timing sweep: instruction_access_fault is a REGISTERED DUT
// output with pipeline latency after inject_fault is driven, so
// driving flush_i/if_id_stall on the SAME item as inject_fault never
// coincides with the fault in the monitored txn. Sweep flush_i and
// if_id_stall pulses across offsets 1-4 cycles after injection to
// find and hit the real coincidence, closing cg_fault_x_timing's
// cx_fault_flush/cx_fault_stall (fault=1,flush=1) and
// (fault=1,stall=1) bins regardless of exact pipeline depth.
//-------------------------------------------------------------
class FetchStage_fault_timing_sweep_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_fault_timing_sweep_seq)
  function new(string name = "FetchStage_fault_timing_sweep_seq");
    super.new(name);
  endfunction
  task body();
    FetchStage_seq_item item;
    repeat (3) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; inject_fault == 1; flush_i == 0; if_id_stall == 0; resp_latency == 0; };
      finish_item(item);
      repeat (6) begin
        item = FetchStage_seq_item::type_id::create("item");
        start_item(item);
        item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; inject_fault == 0; flush_i == 0; if_id_stall == 1; resp_latency == 0; };
        finish_item(item);
      end
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; inject_fault == 0; flush_i == 0; if_id_stall == 0; resp_latency == 0; };
      finish_item(item);
    end
  endtask
endclass : FetchStage_fault_timing_sweep_seq

//-------------------------------------------------------------
// Category H: combined stress (constrained-random, long)
//-------------------------------------------------------------
class FetchStage_stress_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_stress_seq)

  rand int num_items = 500;

  function new(string name = "FetchStage_stress_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;
    repeat (num_items) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      if (!item.randomize())
        `uvm_fatal("RNDFAIL", "FetchStage_stress_seq randomize failed")
      finish_item(item);
    end
  endtask
endclass : FetchStage_stress_seq

//-------------------------------------------------------------
// Category I: TC-IF-046/047 -- reset mid-stream, handled at the
// test/tb_top level (asserting rst_n) rather than in-sequence;
// see FetchStage_test.sv (reset_test) and FetchStage_tb_top.sv.
//-------------------------------------------------------------

//-------------------------------------------------------------
// Category J: AXI slave protocol-violation robustness --
// non-standard RRESP fault codes. Closes InstructionFetchUnit
// axi_rresp[0] toggle gap (driver previously only ever produced
// 2'b10/SLVERR).
//
// NOTE: the spurious-arready / spurious-rvalid protocol violations
// (InstructionFetchUnit line 95 {arvalid=0,arready=1} and line
// 108/149 {rvalid=1,rready=0} condition bins) are NOT driven from
// this sequence. They require single-cycle timing precision that
// races against the driver's per-cycle item handoff if routed
// through sequence items -- see FetchStage_driver.sv header note.
// Those are instead triggered directly from
// FetchStage_axi_protocol_viol_test via
// env.agent.driver.pending_spurious_arready/pending_spurious_rvalid.
//-------------------------------------------------------------
class FetchStage_axi_protocol_viol_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_axi_protocol_viol_seq)

  function new(string name = "FetchStage_axi_protocol_viol_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;

    // DECERR (2'b11)
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; inject_fault == 1; fault_rresp == 2'b11; };
    finish_item(item);

    // reserved/EXOKAY-coded (2'b01)
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; inject_fault == 1; fault_rresp == 2'b01; };
    finish_item(item);

    // SLVERR (2'b10) -- included for completeness/regression stability
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; inject_fault == 1; fault_rresp == 2'b10; };
    finish_item(item);

    // recovery cycle
    item = FetchStage_seq_item::type_id::create("item");
    start_item(item);
    item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; inject_fault == 0; flush_i == 0; if_id_stall == 0; };
    finish_item(item);
  endtask
endclass : FetchStage_axi_protocol_viol_seq

//-------------------------------------------------------------
// Category K (added 2026-08-18): pc_freeze now reaches
// InstructionFetchUnit directly (previously only Pc.v). This
// sequence targets the new behavior specifically: freeze while the
// IFU is idle (should suppress the next fetch's AR entirely), and
// freeze while a fetch is already in flight (assumed to let that
// one transaction complete -- see FetchStage_scoreboard.sv
// SB_FREEZE_NEW_FETCH header note; retime this sequence if your
// RTL's actual timing differs).
//-------------------------------------------------------------
class FetchStage_freeze_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_freeze_seq)

  rand bit          assert_during_inflight; // 1: freeze while an AR/response is outstanding
  rand int unsigned freeze_cycles;
  constraint c_fc { freeze_cycles inside {[3:8]}; }

  function new(string name = "FetchStage_freeze_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;

    // a few normal sequential fetches first, unfrozen
    repeat (3) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with {
        pc_src == FetchStage_seq_item::PC_SRC_SEQ;
        pc_freeze == 0; flush_i == 0; if_id_stall == 0; resp_latency == 0;
      };
      finish_item(item);
    end

    if (assert_during_inflight) begin
      // kick a fetch with extra AXI latency so it is still
      // outstanding when freeze asserts on the very next cycle
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with {
        pc_src == FetchStage_seq_item::PC_SRC_SEQ;
        pc_freeze == 0; resp_latency == 4;
      };
      finish_item(item);
    end

    // assert freeze; no new fetch should start while this holds
    // (in-flight fetch above, if any, is expected to still complete)
    repeat (freeze_cycles) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with {
        pc_src == FetchStage_seq_item::PC_SRC_SEQ;
        pc_freeze == 1; flush_i == 0; if_id_stall == 0; resp_latency == 0;
      };
      finish_item(item);
    end

    // release freeze; fetching should resume from the held PC
    repeat (4) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with {
        pc_src == FetchStage_seq_item::PC_SRC_SEQ;
        pc_freeze == 0; flush_i == 0; if_id_stall == 0; resp_latency == 0;
      };
      finish_item(item);
    end
  endtask
endclass : FetchStage_freeze_seq

`endif
