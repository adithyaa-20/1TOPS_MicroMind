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
      // JALR: modeled via PC_SRC_TARGET + jalr_pc, per seq_item note --
      // confirm real mux encoding has/needs a distinct JALR select.
      3: item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_TARGET; jalr_pc == {local::redirect_addr[31:1], 1'b0}; };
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

  rand int unsigned fill_cycles  = 20; // was 8: insufficient to reach
                                          // BUF_FULL (depth=4) once AXI
                                          // response latency is accounted
                                          // for. Bumped 2026-07-16.
  rand int unsigned drain_cycles = 20;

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
    // drain: stop stalling, no new redirects, let IF/ID consume
    repeat (drain_cycles) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; if_id_stall == 0; flush_i == 0; };
      finish_item(item);
    end
  endtask
endclass : FetchStage_buffer_fill_drain_seq

//-------------------------------------------------------------
// Category E: TC-IF-024..030 -- flush scenarios
//-------------------------------------------------------------
class FetchStage_flush_seq extends uvm_sequence #(FetchStage_seq_item);
  `uvm_object_utils(FetchStage_flush_seq)

  rand int unsigned pre_fill_cycles;   // 0 = flush on empty (TC-024)
  rand bit          coincide_redirect; // TC-028
  rand bit          back_to_back;      // TC-029

  constraint c_pre { pre_fill_cycles inside {[0:3]}; }

  function new(string name = "FetchStage_flush_seq");
    super.new(name);
  endfunction

  task body();
    FetchStage_seq_item item;

    repeat (pre_fill_cycles) begin
      item = FetchStage_seq_item::type_id::create("item");
      start_item(item);
      item.randomize() with { pc_src == FetchStage_seq_item::PC_SRC_SEQ; if_id_stall == 1; flush_i == 0; };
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
// (drives inject_fault -> memory responder returns RRESP=SLVERR)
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

`endif
