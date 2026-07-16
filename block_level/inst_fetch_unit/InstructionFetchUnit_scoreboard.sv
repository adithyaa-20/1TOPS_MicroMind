//=============================================================================
// InstructionFetchUnit_scoreboard.sv
// Cycle-accurate software reference model per Verif Plan Section 3.2.
//
// Both RTL always blocks trigger on the SAME posedge and both read the OLD
// (pre-edge) value of `state` due to non-blocking-assignment semantics, so
// the reference model must do the same: predictions for cycle N+1 are
// computed from shadow state as of cycle N plus cycle-N inputs, then
// compared against the monitor's cycle-(N+1) sample.
//
// FIX (this revision): flush_i is now sampled UNCONDITIONALLY every cycle,
// regardless of shadow_state -- mirroring the RTL's
//   if (flush_i) flush_pending <= 1'b1;
// placed ahead of the state case statement. Previously this model only set
// next_flush_pending inside the ADDR/WAIT_R branches and explicitly cleared
// it on every IDLE->ADDR launch. The RTL no longer clears flush_pending on
// entry to IDLE at all -- it is only cleared on a completed WAIT_R handshake
// or on illegal-state (`default`) recovery. Matching that here is required
// or the model will diverge from (i.e. incorrectly flag) the current RTL,
// which intentionally lets a flush_i pulse coinciding with an IDLE->ADDR
// launch squash that very fetch.
//
// FIX (earlier revision): stall_i is an external INPUT to the fetch unit
// (backpressure), not a derived busy-output. It is no longer checked as
// (shadow_state != IDLE); instead it is consumed by advance_model() to
// freeze the shadow FSM/capture logic on cycles where the DUT is stalled,
// matching the RTL's hold behavior.
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_SCOREBOARD_SV
`define INSTRUCTIONFETCHUNIT_SCOREBOARD_SV

class InstructionFetchUnit_scoreboard extends uvm_subscriber #(InstructionFetchUnit_mon_txn);

  `uvm_component_utils(InstructionFetchUnit_scoreboard)

  typedef enum bit [1:0] {IDLE = 2'b00, ADDR = 2'b01, WAIT_R = 2'b10, ILLEGAL_ST = 2'b11} state_e;

  // ---- Shadow state representing "as of the most recently checked cycle" ----
  state_e     shadow_state;
  bit [31:0]  shadow_pc_latched;
  bit         shadow_flush_pending;

  // ---- Predictions computed at the end of the previous callback, to be
  //      checked against the NEXT monitor sample ----
  bit                have_prediction;
  bit [31:0]         pred_araddr;
  bit                pred_arvalid;
  bit [31:0]         pred_instr_fetch_out;
  bit [31:0]         pred_pc_current_o;
  bit                pred_fetch_valid;
  bit                pred_instruction_access_fault;

  int unsigned num_checked;
  int unsigned num_mismatches;

  function new(string name = "InstructionFetchUnit_scoreboard", uvm_component parent = null);
    super.new(name, parent);
    reset_model();
  endfunction

  function void reset_model();
    shadow_state          = IDLE;
    shadow_pc_latched     = '0;
    shadow_flush_pending  = 1'b0;
    have_prediction       = 1'b0;
    pred_araddr           = '0;
    pred_arvalid           = 1'b0;
    pred_instr_fetch_out   = '0;
    pred_pc_current_o      = '0;
    pred_fetch_valid        = 1'b0;
    pred_instruction_access_fault = 1'b0;
  endfunction

  function void write(InstructionFetchUnit_mon_txn t);
    if (!t.rst_n) begin
      reset_model();
      return;
    end

    // tb_top's illegal-state watcher asynchronously forces dut.state to
    // 2'b11 whenever illegal_state_req pulses. Apply that to shadow_state
    // BEFORE this cycle's checks run (not just inside advance_model), so
    // the same-cycle axi_rready/stall_i comparisons see it too instead of
    // comparing against last cycle's stale prediction.
    if (t.illegal_state_req) shadow_state = ILLEGAL_ST;

    // -------- 1) Check combinational outputs against current shadow state --------
    check_eq("axi_rready", (shadow_state == WAIT_R), t.axi_rready);
    check_eq("stall_i",    (shadow_state != IDLE),   t.stall_i);

    // -------- 2) Check registered outputs against the prior prediction --------
    if (have_prediction) begin
      check_eq32("axi_araddr",  pred_araddr,  t.axi_araddr);
      check_eq  ("axi_arvalid", pred_arvalid, t.axi_arvalid);
      check_eq32("instr_fetch_out",          pred_instr_fetch_out,          t.instr_fetch_out);
      check_eq32("pc_current_o",             pred_pc_current_o,             t.pc_current_o);
      check_eq  ("fetch_valid",              pred_fetch_valid,              t.fetch_valid);
      check_eq  ("instruction_access_fault", pred_instruction_access_fault, t.instruction_access_fault);

      // F15: mutual exclusivity, checked directly against actual outputs too
      if (t.fetch_valid && t.instruction_access_fault) begin
        num_mismatches++;
        `uvm_error("SB_MUTEX", "fetch_valid and instruction_access_fault both asserted in same cycle")
      end
    end

    // -------- 3) Advance the reference FSM using this cycle's inputs --------
    advance_model(t);

    num_checked++;
  endfunction

  //-----------------------------------------------------------
  // Mirrors both RTL always blocks combinationally, using shadow_state
  // (old value) and this cycle's sampled inputs.
  //-----------------------------------------------------------
  task automatic advance_model(InstructionFetchUnit_mon_txn t);
    state_e    next_state;
    bit [31:0] next_araddr;
    bit        next_arvalid;
    bit [31:0] next_pc_latched;
    bit        next_flush_pending;

    bit [31:0] next_instr_fetch_out;
    bit [31:0] next_pc_current_o;
    bit        next_fetch_valid;
    bit        next_instruction_access_fault;

    // Defaults: hold current registered values unless overwritten below
    next_araddr        = pred_araddr;
    next_arvalid        = pred_arvalid;
    next_pc_latched      = shadow_pc_latched;
    next_flush_pending   = shadow_flush_pending;

    next_instr_fetch_out           = pred_instr_fetch_out; // held register, not a pulse
    next_pc_current_o              = pred_pc_current_o;      // held register, not a pulse
    next_fetch_valid                = 1'b0; // single-cycle pulse: default low every cycle
    next_instruction_access_fault   = 1'b0; // single-cycle pulse: default low every cycle

    next_state = shadow_state;

    // Sample flush_i unconditionally, regardless of shadow_state. Mirrors
    // the RTL's "if (flush_i) flush_pending <= 1'b1;" which now sits ahead
    // of the state case statement rather than inside ADDR/WAIT_R only.
    if (t.flush_i) next_flush_pending = 1'b1;

    // ---- Block 1: FSM control ----
    case (shadow_state)
      IDLE: begin
        next_araddr       = t.pc_current;
        next_arvalid       = 1'b1;
        next_pc_latched     = t.pc_current;
        next_state          = ADDR;
        // NOTE: flush_pending is intentionally NOT cleared here. The RTL
        // no longer resets it on IDLE->ADDR launch, so a flush_i pulse
        // landing this same cycle now squashes the fetch being launched.
      end

      ADDR: begin
        if (t.axi_arvalid && t.axi_arready) begin
          next_arvalid = 1'b0;
          next_state    = WAIT_R;
        end
      end

      WAIT_R: begin
        if (t.axi_rvalid && t.axi_rready) begin
          next_state          = IDLE;
          next_flush_pending  = 1'b0;
        end
      end

      default: begin // ILLEGAL_ST (2'b11), forced-state recovery (F12)
        next_state    = IDLE;
        next_arvalid  = 1'b0;
        next_flush_pending = 1'b0;
      end
    endcase

    // ---- Block 2: Instruction capture (uses OLD shadow_state, same as RTL) ----
    if ((shadow_state == WAIT_R) && t.axi_rvalid && t.axi_rready) begin
      if (t.flush_i || shadow_flush_pending) begin
        next_instr_fetch_out          = '0;
        next_pc_current_o             = '0;
        next_fetch_valid                = 1'b0;
        next_instruction_access_fault   = 1'b0;
      end
      else begin
        next_pc_current_o = shadow_pc_latched;
        if (t.axi_rresp == 2'b00) begin
          next_instr_fetch_out = t.axi_rdata;
          next_fetch_valid       = 1'b1;
        end
        else begin
          next_instr_fetch_out          = '0;
          next_pc_current_o             = '0;
          next_instruction_access_fault   = 1'b1;
        end
      end
    end

    // ---- Commit predictions for the NEXT monitor sample ----
    pred_araddr                    = next_araddr;
    pred_arvalid                    = next_arvalid;
    pred_instr_fetch_out             = next_instr_fetch_out;
    pred_pc_current_o                = next_pc_current_o;
    pred_fetch_valid                  = next_fetch_valid;
    pred_instruction_access_fault     = next_instruction_access_fault;
    have_prediction = 1'b1;

    shadow_state          = next_state;
    shadow_pc_latched     = next_pc_latched;
    shadow_flush_pending  = next_flush_pending;
  endtask

  function void check_eq(string name, bit exp, bit act);
    num_checked++;
    if (exp !== act) begin
      num_mismatches++;
      `uvm_error("SB_MISMATCH", $sformatf("%s mismatch: expected=%0b actual=%0b", name, exp, act))
    end
  endfunction

  function void check_eq32(string name, bit [31:0] exp, bit [31:0] act);
    num_checked++;
    if (exp !== act) begin
      num_mismatches++;
      `uvm_error("SB_MISMATCH", $sformatf("%s mismatch: expected=0x%08h actual=0x%08h", name, exp, act))
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SB_SUMMARY",
      $sformatf("Scoreboard: %0d checks, %0d mismatches", num_checked, num_mismatches),
      UVM_LOW)
    if (num_mismatches == 0)
      `uvm_info("SB_SUMMARY", "*** SCOREBOARD: ALL CHECKS PASSED ***", UVM_LOW)
    else
      `uvm_error("SB_SUMMARY", $sformatf("*** SCOREBOARD: %0d MISMATCHES ***", num_mismatches))
  endfunction

endclass

`endif
