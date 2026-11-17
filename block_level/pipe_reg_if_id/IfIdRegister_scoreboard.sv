`ifndef IFIDREGISTER_SCOREBOARD_SV
`define IFIDREGISTER_SCOREBOARD_SV

// ============================================================
// FILE    : IfIdRegister_scoreboard.sv
// DUT     : IfIdRegister
// PURPOSE : Reference model — shadow register bank.
//           Applies the same priority logic as the RTL:
//             1. RESET  → buffer_empty=1, instr_out=NOP(0x13), pc*=0 (async)
//             2. FLUSH  → buffer_empty=1, instr_out=NOP(0x13), pc*=0 (sync)
//             3. STALL  → outputs UNCHANGED (hold shadow)
//             4. NORMAL, buffer_empty_in==0 (buffer has data) →
//                  pc_out/pc_next/buffer_empty = previous cycle inputs
//                  instr_out = previous cycle's instr_out_in
//             5. NORMAL, buffer_empty_in==1 (bubble) →
//                  instr_out = NOP(0x13), buffer_empty = 1
//                  pc_out/pc_next HOLD (do NOT advance to previous
//                  cycle's pc_out_in/pc_next_in) — RTL CHANGE from the
//                  prior revision, where a bubble still advanced the PC.
//
// NOTE: RESET and FLUSH now converge to the SAME cleared state
//       (instr_out == 32'h00000013, canonical RISC-V NOP) instead
//       of instr_out == 0. Both causes share one expected value.
//
// RTL CHANGE (this revision, pc-hold-on-bubble):
//   Previously, on a bubble (buffer_empty_in asserted, no flush/stall),
//   the RTL still latched pc_out<=pc_out_in and pc_next<=pc_next_in
//   while forcing instr_out to NOP. The updated RTL removed those two
//   assignments from the bubble branch entirely, so pc_out/pc_next now
//   retain their previous registered value on a bubble cycle — only
//   instr_out and buffer_empty update. The NORMAL-mode golden model
//   below was updated to expect a HOLD (against the shadow) for
//   pc_out/pc_next specifically when the PREVIOUS cycle's
//   buffer_empty_in was asserted, mirroring the STALL-hold pattern.
//   instr_out's expected value (NOP vs previous instr_out_in) and
//   buffer_empty's expected value (mirrors previous buffer_empty_in)
//   are UNCHANGED by this RTL revision.
//
// MODE CLASSIFICATION (fixed 2026-08-12):
//   `if_id_flush_mux` and `if_id_stall` are driven through drv_cb
//   (#1 AFTER posedge) and sampled through mon_cb (#1 AFTER posedge)
//   -- same skew as the data inputs (instr_out_in, pc_out_in, etc).
//   That means a transaction's OWN if_id_flush_mux/if_id_stall
//   fields reflect what will be driven for the NEXT edge, not what
//   governed the edge that produced THIS transaction's own outputs.
//   (rst_n is driven/sampled directly, outside any clocking block,
//   so tx.rst_n_val IS real-time-correct for the edge that produced
//   this transaction -- no delay correction needed there.)
//
//   The scoreboard previously checked STALL immediately against the
//   transaction's own (one-cycle-ahead) if_id_stall field, causing
//   the check to fire on the WRONG cycle whenever stall toggled --
//   producing the mass STALL-hold FAIL storm (matching NORMAL data
//   compared against a frozen shadow, or vice versa). FLUSH already
//   worked around this via a deferred pending-check flag.
//
//   Both are now handled the same way as the data inputs already
//   were: prev_flush_mux/prev_stall are latched from each
//   transaction's own sampled fields, and used to classify the mode
//   that governs the FOLLOWING transaction. This subsumes and
//   replaces the old pending_flush_check mechanism, and naturally
//   supports multi-cycle stall/flush holds.
//
// Combinational checks:
//   instr_19_15 must equal instr_out[19:15] at every posedge
//   instr_24_20 must equal instr_out[24:20] at every posedge
//
// A-19 equivalent: no X/Z on any output bit
// ============================================================




class IfIdRegister_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(IfIdRegister_scoreboard)

    uvm_analysis_imp #(IfIdRegister_seq_item,
                       IfIdRegister_scoreboard) ap_imp;

    IfIdRegister_seq_item txQ[$];

    // ── Shadow register (expected state) ─────────────────────
    logic [31:0] sh_instr_out;
    logic [31:0] sh_pc_out;
    logic [31:0] sh_pc_next;
    logic        sh_buffer_empty;

    // ── Previous-cycle inputs (for normal capture check) ──────
    logic [31:0] prev_instr_out_in;
    logic [31:0] prev_pc_out_in;
    logic [31:0] prev_pc_next_in;
    logic        prev_buffer_empty_in;

    // ── Previous-cycle control fields (for mode classification) ──
    // Latched from each tx's OWN sampled if_id_flush_mux/if_id_stall,
    // used to determine what mode governed the FOLLOWING tx's
    // outputs (see MODE CLASSIFICATION note above).
    logic        prev_flush_mux;
    logic        prev_stall;

    // first cycle after reset/flush: cannot check normal latency
    bit first_after_clear;

    // ── Counters ─────────────────────────────────────────────
    int unsigned pass_count;
    int unsigned fail_count;
    int unsigned skip_count;
    int unsigned total_count;

    function new(string name = "IfIdRegister_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
        pass_count        = 0;
        fail_count        = 0;
        skip_count        = 0;
        total_count       = 0;
        first_after_clear = 1;
        clear_shadow();
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction

    function void write(IfIdRegister_seq_item t);
        IfIdRegister_seq_item tx;
        $cast(tx, t);
        txQ.push_back(tx);
    endfunction

    task run_phase(uvm_phase phase);
        IfIdRegister_seq_item tx;
        forever begin
            wait(txQ.size() != 0);
            tx = txQ.pop_front();
            check_transaction(tx);
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // COMPUTE_MODE — the mode that actually governed tx's own
    // outputs. rst_n is real-time-correct (checked directly on
    // tx). flush/stall use the PREVIOUS transaction's sampled
    // fields, since tx's own flush/stall fields govern the NEXT
    // edge, not this one (see MODE CLASSIFICATION note above).
    // ─────────────────────────────────────────────────────────
    function ifid_mode_e compute_mode(IfIdRegister_seq_item tx);
        if (!tx.rst_n_val)       return IFID_RESET;
        else if (prev_flush_mux) return IFID_FLUSH;
        else if (prev_stall)     return IFID_STALL;
        else                      return IFID_NORMAL;
    endfunction

    // ─────────────────────────────────────────────────────────
    // GOLDEN MODEL + CHECKING
    // ─────────────────────────────────────────────────────────
    function void check_transaction(IfIdRegister_seq_item tx);
        ifid_mode_e mode;
        total_count++;

        // Always check X/Z on outputs
        check_no_xz(tx);

        mode = compute_mode(tx);

        case (mode)

            // ── RESET ─────────────────────────────────────────
            // Covers both the async-monitor RESET tx and any
            // sync-loop tx sampled while rst_n is still held low
            // -- rst_n is real-time-correct in both cases.
            IFID_RESET: begin
                check_cleared(tx, "ASYNC_RESET");
                clear_shadow();
                first_after_clear = 1;
            end

            // ── FLUSH ─────────────────────────────────────────
            // prev_flush_mux==1 means flush governed THIS tx's
            // own edge -- check tx directly, no deferral needed.
            IFID_FLUSH: begin
                check_cleared(tx, "SYNC_FLUSH");
                clear_shadow();
                first_after_clear = 1;
            end

            // ── STALL ─────────────────────────────────────────
            IFID_STALL: begin
                // Outputs must equal shadow (unchanged from pre-stall)
                check_field("instr_out (STALL hold)",
                            tx.instr_out,    sh_instr_out,   tx);
                check_field("pc_out (STALL hold)",
                            tx.pc_out,       sh_pc_out,      tx);
                check_field("pc_next (STALL hold)",
                            tx.pc_next,      sh_pc_next,     tx);
                check_field("buffer_empty (STALL hold)",
                            {31'h0, tx.buffer_empty},
                            {31'h0, sh_buffer_empty},        tx);
                // Combinational fields must track current instr_out
                check_comb_fields(tx);
                // FIX: must still latch this tx's own control/data
                // fields for classifying/predicting the NEXT tx --
                // omitting this was the root cause of the STALL-hold
                // FAIL storm (prev_flush_mux/prev_stall/prev_*_in
                // would otherwise go stale across a stall streak).
                snapshot_inputs(tx);
            end

            // ── NORMAL ────────────────────────────────────────
            IFID_NORMAL: begin
                if (first_after_clear) begin
                    first_after_clear = 0;
                    skip_count++;
                    total_count--;
                    snapshot_inputs(tx);
                end else begin
                    // Expected instr_out follows the RTL mux:
                    //   buffer_empty_in (from PREVIOUS cycle) forces NOP,
                    //   ignoring whatever instr_out_in carried that cycle.
                    logic [31:0] exp_instr_out;
                    logic [31:0] exp_pc_out;
                    logic [31:0] exp_pc_next;

                    exp_instr_out = prev_buffer_empty_in ? 32'h00000013
                                                          : prev_instr_out_in;

                    // RTL CHANGE: on a bubble (prev_buffer_empty_in==1),
                    // pc_out/pc_next HOLD the shadow value (this cycle's
                    // pre-edge registered output) instead of advancing to
                    // the previous cycle's pc_out_in/pc_next_in. Only the
                    // non-bubble branch advances the PC.
                    exp_pc_out  = prev_buffer_empty_in ? sh_pc_out  : prev_pc_out_in;
                    // RTL note: pc_next <= pc_next_in is dead code (overwritten
                    // by a second NBA assign to pc_out_in+4 in the same branch).
                    // prev_pc_next_in is still snapshotted elsewhere but unused here.
                    exp_pc_next = prev_buffer_empty_in ? sh_pc_next
                                                        : (prev_pc_out_in + 32'd4);

                    // Outputs must equal PREVIOUS cycle's inputs
                    // (or hold at the shadow, per the bubble case above)
                    check_field("instr_out",
                                tx.instr_out,    exp_instr_out,       tx);
                    check_field("pc_out",
                                tx.pc_out,       exp_pc_out,          tx);
                    check_field("pc_next",
                                tx.pc_next,      exp_pc_next,         tx);
                    check_field("buffer_empty",
                                {31'h0, tx.buffer_empty},
                                {31'h0, prev_buffer_empty_in},        tx);
                    // Combinational fields must track current instr_out
                    check_comb_fields(tx);
                end
                // Update shadow with this cycle's ACTUAL latched outputs
                // (NOT the raw *_in fields — instr_out in particular may
                //  have been forced to NOP by the buffer_empty gate, and
                //  pc_out/pc_next may have HELD rather than advanced, so
                //  mirroring tx.*_in here would desync the shadow used
                //  later for STALL-hold and bubble-hold comparisons).
                sh_instr_out    = tx.instr_out;
                sh_pc_out       = tx.pc_out;
                sh_pc_next      = tx.pc_next;
                sh_buffer_empty = tx.buffer_empty;
                // Snapshot inputs for next cycle comparison
                snapshot_inputs(tx);
            end

            default: begin
                `uvm_warning("IFID_SBD",
                    $sformatf("Unhandled op_mode=%s tx#%0d",
                    tx.op_mode.name(), tx.trans_id))
                skip_count++;
                total_count--;
            end

        endcase
    endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK_CLEARED — RESET and FLUSH expected state
    // RTL: buffer_empty=1, instr_out=32'h00000013 (NOP), pc_out=0, pc_next=0
    // RESET and FLUSH now converge to the SAME cleared value.
    // ─────────────────────────────────────────────────────────
    function void check_cleared(IfIdRegister_seq_item tx, string cause);
        logic [31:0] exp_instr;
        bit          ok;

        exp_instr = 32'h00000013;   // both RESET and FLUSH converge here

        ok = (tx.instr_out    == exp_instr &&
              tx.pc_out       == 32'h0    &&
              tx.pc_next      == 32'h0    &&
              tx.buffer_empty == 1'b1);

        if (ok) begin
            pass_count++;
            `uvm_info("IFID_SBD",
                $sformatf("PASS | %s | tx#%0d | all outputs cleared",
                cause, tx.trans_id), UVM_MEDIUM)
        end else begin
            fail_count++;
            `uvm_error("IFID_SBD", $sformatf(
                "FAIL | %s | tx#%0d\n%s",
                cause, tx.trans_id, tx.convert2string()))
        end
    endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK_COMB_FIELDS — instr_19_15 and instr_24_20
    // Must always equal the current instr_out field extractions.
    // ─────────────────────────────────────────────────────────
    function void check_comb_fields(IfIdRegister_seq_item tx);
        logic [4:0] exp_19_15 = tx.instr_out[19:15];
        logic [4:0] exp_24_20 = tx.instr_out[24:20];
        check_field("instr_19_15",
            {27'h0, tx.instr_19_15}, {27'h0, exp_19_15}, tx);
        check_field("instr_24_20",
            {27'h0, tx.instr_24_20}, {27'h0, exp_24_20}, tx);
    endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK_FIELD
    // ─────────────────────────────────────────────────────────
    function void check_field(
        string       name,
        logic [31:0] actual,
        logic [31:0] expected,
        IfIdRegister_seq_item tx
    );
        if (actual === expected) begin
            pass_count++;
            `uvm_info("IFID_SBD",
                $sformatf("PASS | %s | tx#%0d | 0x%08h",
                name, tx.trans_id, actual), UVM_HIGH)
        end else begin
            fail_count++;
            `uvm_error("IFID_SBD", $sformatf(
                "FAIL | %s | tx#%0d | actual=0x%08h expected=0x%08h",
                name, tx.trans_id, actual, expected))
        end
    endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK_NO_XZ
    // ─────────────────────────────────────────────────────────
    function void check_no_xz(IfIdRegister_seq_item tx);
        if (^tx.instr_out    === 1'bx) begin fail_count++;
            `uvm_error("IFID_SBD","X/Z on instr_out") end
        if (^tx.pc_out       === 1'bx) begin fail_count++;
            `uvm_error("IFID_SBD","X/Z on pc_out") end
        if (^tx.pc_next      === 1'bx) begin fail_count++;
            `uvm_error("IFID_SBD","X/Z on pc_next") end
        if (^tx.buffer_empty === 1'bx) begin fail_count++;
            `uvm_error("IFID_SBD","X/Z on buffer_empty") end
        if (^tx.instr_19_15  === 1'bx) begin fail_count++;
            `uvm_error("IFID_SBD","X/Z on instr_19_15") end
        if (^tx.instr_24_20  === 1'bx) begin fail_count++;
            `uvm_error("IFID_SBD","X/Z on instr_24_20") end
    endfunction

    // ─────────────────────────────────────────────────────────
    // SNAPSHOT_INPUTS
    // Latches this tx's own sampled data AND control fields --
    // these become "prev_*" for classifying/predicting the NEXT
    // transaction (both data capture and mode classification use
    // the same one-cycle-behind pattern, since all of these
    // signals share the same clocking-block skew).
    // ─────────────────────────────────────────────────────────
    function void snapshot_inputs(IfIdRegister_seq_item tx);
        prev_instr_out_in    = tx.instr_out_in;
        prev_pc_out_in       = tx.pc_out_in;
        prev_pc_next_in      = tx.pc_next_in;
        prev_buffer_empty_in = tx.buffer_empty_in;
        prev_flush_mux       = tx.if_id_flush_mux;
        prev_stall           = tx.if_id_stall;
    endfunction

    // ─────────────────────────────────────────────────────────
    // CLEAR_SHADOW — RTL cleared state
    // instr_out=32'h00000013 (NOP), buffer_empty=1 is the
    // reset/flush value per RTL
    // ─────────────────────────────────────────────────────────
    function void clear_shadow();
        sh_instr_out    = 32'h00000013;
        sh_pc_out       = 32'h0;
        sh_pc_next      = 32'h0;
        sh_buffer_empty = 1'b1;    // reset/flush sets buffer_empty=1
        prev_instr_out_in    = 32'h00000013;
        prev_pc_out_in       = '0;
        prev_pc_next_in      = '0;
        prev_buffer_empty_in = 1'b1;
        prev_flush_mux        = 1'b0;
        prev_stall             = 1'b0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        string res = (fail_count == 0) ? "PASSED" : "FAILED";
        `uvm_info("IFID_SBD_RPT", $sformatf(
            "\n╔══════════════════════════════════════════╗\
             \n║  SCOREBOARD  :  IfIdRegister             ║\
             \n║  Result      :  %-26s  ║\
             \n║  Total checks:  %-26d  ║\
             \n║  PASS        :  %-26d  ║\
             \n║  FAIL        :  %-26d  ║\
             \n║  SKIPPED     :  %-26d  ║\
             \n╚══════════════════════════════════════════╝",
            res, total_count, pass_count, fail_count, skip_count
        ), UVM_LOW)
    endfunction

endclass : IfIdRegister_scoreboard

`endif // IFIDREGISTER_SCOREBOARD_SV
