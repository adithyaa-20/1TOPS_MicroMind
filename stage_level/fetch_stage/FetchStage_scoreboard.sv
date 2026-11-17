//=============================================================
// FetchStage_scoreboard.sv
//
// Reference model for the composed chain: PC mux -> PC+4 -> fetch
// -> prefetch buffer -> IF/ID boundary (instr_out/pc_out, no
// discrete IfIdRegister instantiated in FetchStage.sv as given --
// see note in FetchStage_if.sv).
//
// This predicts pc_current/pc_next_in every cycle (cheap, always
// checkable) and does end-to-end FIFO-order tracking of
// (pc, instr, fault) tuples through the prefetch buffer so
// instr_out/pc_out/illegal_inst-style checks can be done without
// re-implementing buffer occupancy/pointer internals bit-for-bit.
// PC_SRC encoding mirrors FetchStage_seq_item -- update both
// together if the real mux encoding differs.
//
// UPDATE 2026-08-18: RTL change wires pc_freeze directly into
// InstructionFetchUnit (previously it only reached Pc.v). Added a
// freeze-aware check in track_axi_and_buffer(): see
// SB_FREEZE_NEW_FETCH below. This is built on an ASSUMPTION about
// the new pc_freeze semantics inside IFU (freeze == no NEW AR
// while idle-and-frozen; an in-flight transaction is allowed to
// complete). Confirm against the actual updated
// InstructionFetchUnit.v and retime/relax the check if the real
// RTL behaves differently (e.g. also holds RREADY, or aborts an
// in-flight transaction).
//=============================================================
`ifndef FETCHSTAGE_SCOREBOARD_SV
`define FETCHSTAGE_SCOREBOARD_SV

class FetchStage_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(FetchStage_scoreboard)

  uvm_analysis_imp #(FetchStage_txn, FetchStage_scoreboard) ap_imp;

  // Must mirror header.vh exactly - RTL uses a 3-bit, 5-value
  // encoding, not 2-bit/4-value. Previous 2-bit encoding silently
  // mismapped JALR_PC(2)->MRET and MRET_PC(3)->TRAP, and had no slot
  // for TRAP_PC(4) at all. Fixed 2026-07-16 after SB_PC_MISMATCH
  // investigation showed total prediction divergence on any JALR.
  localparam bit [2:0] PC_SRC_SEQ    = 3'd0; // PC_NEXT_IN
  localparam bit [2:0] PC_SRC_TARGET = 3'd1; // PC_TARGET
  localparam bit [2:0] PC_SRC_JALR   = 3'd2; // JALR_PC
  localparam bit [2:0] PC_SRC_MRET   = 3'd3; // MRET_PC
  localparam bit [2:0] PC_SRC_TRAP   = 3'd4; // TRAP_PC

  bit [31:0] pred_pc_current;
  bit        pred_valid;      // predicted pc_current is meaningful yet
  bit        first_sample;
  // DUT has one extra cycle of reset-release latency before pc_current
  // starts advancing. Model must resync once more here, or the
  // prediction runs permanently one cycle ahead from sample #2 on.
  bit        warmup_done;

  // FIFO shadow model of what should reach the IF/ID boundary,
  // pushed when a fetch completes (rvalid seen, not flushed) and
  // popped whenever !if_id_stall && !buffer_empty (mirrors
  // read_enable = ~if_id_stall in FetchStage.sv).
  typedef struct packed {
    bit [31:0] pc;
    bit [31:0] instr;
    bit        fault;
  } fetch_entry_t;
  fetch_entry_t shadow_q[$];
  // Holds a popped entry for one cycle, to match PrefetchBuffer.v's
  // registered read latency (pop this cycle -> compare next cycle).
  fetch_entry_t pending_e;
  bit           pending_valid;

  bit prev_rvalid, prev_rvalid_addr_flushed;
  // Latched flush condition for an outstanding fetch. RTL's
  // InstructionFetchUnit.v latches flush_pending if flush_i pulses
  // during ADDR/WAIT_R, then discards the result at R-handshake
  // using (flush_i || flush_pending) -- NOT just live flush_i. If
  // flush deasserts before the R-handshake completes, checking only
  // live t.flush_i at that moment misses the drop and pushes a
  // phantom entry into shadow_q, corrupting FIFO order.
  bit outstanding_flush_pending;
  bit           flush_pending_shadow;  // mirrors RTL flush_pending: sticky on ANY flush_i, cleared at R-handshake resolve
  // fetch_valid in InstructionFetchUnit.v is a REGISTERED
  // (non-blocking) output: it goes high the cycle AFTER
  // rvalid&&rready is seen in WAIT_R, not the same cycle. The real
  // fifo_write = fetch_valid && !Buffer_full decision therefore
  // happens one cycle later than the R-handshake, using whatever
  // buffer_full is at THAT cycle -- which can differ from the
  // R-handshake cycle if a pop drains the buffer in between. Must
  // hold the candidate entry one cycle and resolve push/drop then.
  fetch_entry_t pending_push_e;
  bit           pending_push_valid;
  bit           pending_push_flush;
  bit           ar_requested;
  bit           flush_i_d1;  // t.flush_i delayed 1 cycle, to cover a
                              // 1-cycle monitor sampling skew vs real DUT
  bit [31:0] outstanding_pc;
  bit        outstanding_valid;

  // ---- pc_freeze -> IFU tracking (added 2026-08-18) ----
  // Snapshot of "IFU idle" and "pc_freeze held" taken at the END of
  // the previous sampled cycle, compared against THIS cycle's new
  // AR assertion. See SB_FREEZE_NEW_FETCH check below.
  bit was_idle_prev;
  bit was_freeze_prev;

  int unsigned mismatch_count;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap_imp = new("ap_imp", this);
    first_sample = 1;
  endfunction

  // ----------------------------------------------------------
  // write(): called once per sampled cycle from the monitor
  // ----------------------------------------------------------
  function void write(FetchStage_txn t);
    // Mid-stream reset resync (TC-IF-046/047): the DUT clears all
    // FSM/buffer state on any rst_n deassertion, not just power-on.
    // Without this, a reset firing after warmup_done stays latched
    // forever and the model silently diverges from a freshly-reset
    // DUT for the rest of the test.
    if (!t.rst_n) begin
      first_sample              = 1;
      warmup_done                = 0;
      outstanding_valid          = 0;
      ar_requested                = 0;
      flush_i_d1                  = 0;
      outstanding_flush_pending  = 0;
      flush_pending_shadow       = 0;
      pending_push_valid          = 0;
      pending_push_flush          = 0;
      pending_valid                = 0;
      was_idle_prev                = 0;
      was_freeze_prev              = 0;
      shadow_q.delete();
      return;
    end

    if (first_sample) begin
      // can't predict pc_current on the very first observed edge
      // (reset-release timing dependent) -- sync off the DUT once,
      // then predict from there.
      pred_pc_current = t.pc_current;
      first_sample = 0;
    end else if (!warmup_done) begin
      // DUT has one additional cycle of reset-release latency before
      // pc_current actually starts advancing -- resync again here,
      // don't flag as a mismatch, then check normally from here on.
      pred_pc_current = t.pc_current;
      warmup_done = 1;
    end else begin
      check_pc_current(t);
    end

    predict_next_pc(t);

    track_axi_and_buffer(t);

    // pc_next_in should always equal pc_current + 4, every cycle,
    // per TC-IF-007 ("verified ... not just adder pins")
    if (t.pc_next_in !== (t.pc_current + 32'd4)) begin
      `uvm_error("SB_PC4_MISMATCH",
        $sformatf("pc_next_in=0x%0h != pc_current+4=0x%0h",
                   t.pc_next_in, t.pc_current + 32'd4))
      mismatch_count++;
    end

    // fault/flush interaction: a fault-flagged entry must never
    // surface at the IF/ID boundary if a flush retired it first --
    // enforced structurally by shadow_q handling in
    // track_axi_and_buffer(), not re-checked here.
  endfunction

  // ----------------------------------------------------------
  // pc_current prediction (TC-IF-001..006, 046/047)
  // ----------------------------------------------------------
  function void check_pc_current(FetchStage_txn t);
    if (t.pc_current !== pred_pc_current) begin
      `uvm_error("SB_PC_MISMATCH",
        $sformatf("pc_current=0x%0h expected=0x%0h (pc_src=%0d flush=%0b stall=%0b buf_full=%0b buf_empty=%0b freeze=%0b)",
                   t.pc_current, pred_pc_current, t.pc_src, t.flush_i, t.if_id_stall, t.buffer_full, t.buffer_empty, t.pc_freeze))
      mismatch_count++;
    end
  endfunction

  function void predict_next_pc(FetchStage_txn t);
    // Freeze condition must mirror Pc.v exactly:
    //   newpc_freeze = pc_freeze | buffer_full
    // buffer_full was not previously observable at this boundary;
    // now that it is wired end-to-end (2026-07-16), the model must
    // freeze on it too, or pred_pc_current silently over-advances
    // whenever the prefetch buffer fills and the real PC holds.
    // NOTE: this Pc.v-level freeze behavior is unaffected by the
    // 2026-08-18 IFU rewiring -- Pc.v's own pc_freeze input didn't
    // change, only InstructionFetchUnit gained a new one.
    if (t.pc_freeze || t.buffer_full) begin
      // TC-IF-009: PC held during stall/freeze/buffer-full
      pred_pc_current = pred_pc_current;
      return;
    end
    case (t.pc_src)
      PC_SRC_SEQ:    pred_pc_current = pred_pc_current + 32'd4;
      PC_SRC_TARGET: pred_pc_current = t.pc_target;
      PC_SRC_JALR:   pred_pc_current = t.jalr_pc;
      PC_SRC_MRET:   pred_pc_current = t.mret_pc;
      PC_SRC_TRAP:   pred_pc_current = t.trap_pc;
      default:       pred_pc_current = pred_pc_current + 32'd4;
    endcase
  endfunction

  // ----------------------------------------------------------
  // AXI completion -> shadow FIFO push, buffer pop tracking
  // ----------------------------------------------------------
  function void track_axi_and_buffer(FetchStage_txn t);

    // ---- pc_freeze -> IFU: no NEW fetch may start while frozen ----
    // ASSUMPTION (please confirm against your updated
    // InstructionFetchUnit.v): pc_freeze now also freezes the IFU's
    // FSM, so no NEW AXI read is issued while it is asserted. An
    // already in-flight AXI transaction is assumed to still complete
    // normally (aborting mid-transaction would violate AXI4-Lite
    // protocol). "Idle" here means no AR already in progress
    // (ar_requested) and no outstanding response pending
    // (outstanding_valid), both snapshotted at the end of the
    // previous cycle. If your RTL's actual semantics differ (e.g.
    // it also suppresses rready, or aborts an in-flight response),
    // adjust this check and/or was_idle_prev's definition to match.
    if (was_freeze_prev && was_idle_prev && t.axi_arvalid) begin
      `uvm_error("SB_FREEZE_NEW_FETCH",
        $sformatf("New AR asserted (araddr=0x%0h) while pc_freeze was held with IFU idle last cycle -- IFU should not start a new fetch while frozen",
                   t.axi_araddr))
      mismatch_count++;
    end

    if (t.flush_i)
      flush_pending_shadow = 1;
    // detect AR handshake to remember which PC this fetch was for
    if ((t.flush_i || flush_i_d1) && ar_requested && !outstanding_valid) begin
      outstanding_flush_pending = 1;
    end
    if (t.axi_arvalid && !ar_requested && !outstanding_valid) begin
      ar_requested = 1;
    end
    if (t.flush_i && outstanding_valid) begin
      outstanding_flush_pending = 1;
    end
    if (t.axi_arvalid && t.axi_arready && !outstanding_valid) begin
      outstanding_pc    = t.axi_araddr;
      outstanding_valid = 1;
      ar_requested      = 0;
    end

    // Resolve a push queued on the PREVIOUS cycle (see below): the
    // real fifo_write decision uses buffer_full/flush as of THIS
    // cycle, one cycle after the R-handshake, matching fetch_valid's
    // registered latency in InstructionFetchUnit.v.
    if (pending_push_valid) begin
      // instruction_access_fault is a registered IFU output that
      // pulses exactly one cycle after the R-handshake, UNCONDITIONALLY
      // (not gated by if_id_stall/buffer_empty like the buffer-pop
      // path used for instr_out/pc_out). Checking it via pending_valid
      // (buffer-pop-gated) mismatches real timing whenever a stall
      // delays the pop -- check it here instead, at the same one-
      // cycle-after-handshake point pending_push_valid resolves,
      // regardless of flush/buffer-full (which govern whether the
      // entry gets PUSHED, not whether the fault pulse itself fired).
      begin
        bit expected_fault = pending_push_e.fault && !pending_push_flush;
        if (t.instruction_access_fault !== expected_fault) begin
          `uvm_error("SB_FAULT_MISMATCH",
            $sformatf("instruction_access_fault=%0b expected=%0b (pc=0x%0h)",
                       t.instruction_access_fault, expected_fault, pending_push_e.pc))
          mismatch_count++;
        end
      end
      if (!t.flush_i && !flush_i_d1 && !outstanding_flush_pending && !pending_push_flush && !t.buffer_full && !pending_push_e.fault) begin
        shadow_q.push_back(pending_push_e);
      end
      pending_push_valid = 0;
      pending_push_flush = 0;
    end
    // detect R handshake completion -> a fetch result exists
    if (t.axi_rvalid && t.axi_rready && outstanding_valid) begin
      fetch_entry_t e;
      e.pc    = outstanding_pc;
      e.instr = t.axi_rdata;
      e.fault = (t.axi_rresp != 2'b00);
      pending_push_e     = e;
      pending_push_valid = 1;
      pending_push_flush = t.flush_i || outstanding_flush_pending || flush_pending_shadow;
      flush_pending_shadow = 0;
      outstanding_valid        = 0;
      outstanding_flush_pending = 0;
    end

    // Latch flush for any currently-outstanding fetch, mirroring
    // RTL's flush_pending capture in ADDR/WAIT_R.
    if (t.flush_i && outstanding_valid) begin
      outstanding_flush_pending = 1;
    end
    // TC-IF-022/026/041: flush clears in-flight shadow entries
    if (t.flush_i) begin
      shadow_q.delete();
      // A flush also invalidates any pending registered-read compare:
      // RTL zeroes instr_fetch_out/pc_current_o on flush (see
      // InstructionFetchUnit.v flush_pending handling), so a stale
      // pending_e from the cycle before flush must not be checked
      // against this cycle's (now-flushed) instr_out/pc_out.
      pending_valid = 0;
      // A flush landing between the R-handshake and the deferred
      // push-resolve cycle must also cancel that queued push -- the
      // real fetch_valid pulse (and thus fifo_write) is itself gated
      // by (flush_i || flush_pending) at resolve time, so RTL would
      // discard it too.
      pending_push_valid = 0;
      pending_push_flush = 0;
    end

    // Buffer read is a REGISTERED read (PrefetchBuffer.v: inst_out_in/
    // PC_out_in driven by always @(posedge clk), non-blocking assign).
    // Asserting the read condition this cycle makes data appear on
    // instr_out/pc_out NEXT cycle -- so the compare must trail the pop
    // by exactly one cycle via a pending holding entry, not compare
    // immediately against the same-cycle pop.
    // 1) Compare THIS cycle's instr_out/pc_out against what was popped
    //    on the PREVIOUS cycle (if anything was popped then).
    if (pending_valid) begin
      if (t.instr_out !== pending_e.instr) begin
        `uvm_error("SB_INSTR_MISMATCH",
          $sformatf("instr_out=0x%0h expected=0x%0h (pc=0x%0h)",
                     t.instr_out, pending_e.instr, pending_e.pc))
        mismatch_count++;
      end
      if (t.pc_out !== pending_e.pc) begin
        `uvm_error("SB_PCOUT_MISMATCH",
          $sformatf("pc_out=0x%0h expected=0x%0h", t.pc_out, pending_e.pc))
        mismatch_count++;
      end
      pending_valid = 0;
    end
    // 2) Pop on the same read_enable condition as the RTL
    // (read_enable = ~if_id_stall), guarded by non-empty shadow.
    // Result is held in `pending_e` and checked next cycle (step 1
    // above), not compared now.
    // Trust real RTL's buffer_empty as authoritative for the pop
    // gate, matching read_enable && !Buffer_Empty_in exactly -- do
    // NOT additionally gate on shadow_q.size(). shadow_q's push
    // (via the deferred pending_push mechanism) and real
    // PrefetchBuffer.v's registered count/Buffer_Empty_in update
    // land on the same cycle by design, but shadow_q.size() becomes
    // visible to SystemVerilog code immediately within that cycle
    // while t.buffer_empty is sampled via the clocking block --
    // double-gating on both risked a one-cycle skew that silently
    // dropped a pop and permanently offset shadow_q's FIFO order
    // relative to the real buffer.
    if (!t.if_id_stall && !t.buffer_empty && !t.flush_i) begin
      if (shadow_q.size() == 0) begin
        `uvm_error("SB_SHADOW_UNDERFLOW",
          $sformatf("Popping empty shadow_q while buffer_empty=0 -- model desync"))
      end else begin
        pending_e     = shadow_q.pop_front();
        pending_valid = 1;
      end
    end
      flush_i_d1 = t.flush_i;

    // snapshot for next cycle's SB_FREEZE_NEW_FETCH check -- taken
    // last, after this cycle's ar_requested/outstanding_valid updates
    // above have settled.
    was_idle_prev   = !ar_requested && !outstanding_valid;
    was_freeze_prev = t.pc_freeze;
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SB_SUMMARY",
      $sformatf("FetchStage_scoreboard: %0d mismatches", mismatch_count),
      UVM_LOW)
  endfunction

endclass : FetchStage_scoreboard

`endif
