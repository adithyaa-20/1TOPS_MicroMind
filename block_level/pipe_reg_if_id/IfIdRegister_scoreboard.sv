
`ifndef IFIDREGISTER_SCOREBOARD_SV
`define IFIDREGISTER_SCOREBOARD_SV

// ============================================================
// FILE    : IfIdRegister_scoreboard.sv
// DUT     : IfIdRegister
// PURPOSE : Reference model — shadow register bank.
//           Applies the same priority logic as the RTL:
//             1. RESET  → buffer_empty=1, others=0 (async)
//             2. FLUSH  → buffer_empty=1, others=0 (sync)
//             3. STALL  → outputs UNCHANGED (hold shadow)
//             4. NORMAL → outputs = previous cycle inputs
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

    // first cycle after reset/flush: cannot check normal latency
    bit first_after_clear;

    // ── Counters ─────────────────────────────────────────────
    int unsigned pass_count;
    int unsigned fail_count;
    int unsigned skip_count;
    int unsigned total_count;
    // ── Deferred flush check (RTL clears flush on NEXT posedge,
    //    per DUT: outputs <= 0 registered on if_id_flush_mux) ──
    bit          pending_flush_check;
    int unsigned pending_flush_id;

    function new(string name = "IfIdRegister_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
        pass_count        = 0;
        fail_count        = 0;
        skip_count        = 0;
        total_count       = 0;
        first_after_clear = 1;
        pending_flush_check = 0;
        pending_flush_id     = 0;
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
    // GOLDEN MODEL + CHECKING
    // ─────────────────────────────────────────────────────────
    function void check_transaction(IfIdRegister_seq_item tx);
        total_count++;

        // Always check X/Z on outputs
        check_no_xz(tx);

        // ── Deferred SYNC_FLUSH check ─────────────────────────
        // RTL clears outputs on the posedge AFTER if_id_flush_mux
        // was sampled high (non-blocking assignment), so the
        // cleared state must be verified against THIS tx's
        // outputs -- one cycle later than the flush was asserted.
        if (pending_flush_check) begin
            check_cleared(tx, "SYNC_FLUSH");
            pending_flush_check = 0;
        end

        case (tx.op_mode)

            // ── RESET ─────────────────────────────────────────
            IFID_RESET: begin
                // Expected: buffer_empty=1, all others=0
                check_cleared(tx, "ASYNC_RESET");
                clear_shadow();
                first_after_clear = 1;
            end

            // ── FLUSH ─────────────────────────────────────────
            IFID_FLUSH: begin
                // Outputs sampled one cycle after flush edge --
                // defer the actual check to the NEXT transaction
                // (see pending_flush_check handling above).
                pending_flush_check = 1;
                pending_flush_id     = tx.trans_id;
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
                // NOTE: inputs are NOT snapshotted during stall
            end

            // ── NORMAL ────────────────────────────────────────
            IFID_NORMAL: begin
                // AFTER
                       if (first_after_clear) begin
                       first_after_clear = 0;
                       skip_count++;
                       total_count--;
                       sh_instr_out    = tx.instr_out_in;   // ✅ add
                       sh_pc_out       = tx.pc_out_in;      // ✅ add
                       sh_pc_next      = tx.pc_next_in;     // ✅ add
                       sh_buffer_empty = tx.buffer_empty_in;// ✅ add
                       snapshot_inputs(tx);                 // ✅ add
                    end else begin
                    // Outputs must equal PREVIOUS cycle's inputs
                    check_field("instr_out",
                                tx.instr_out,    prev_instr_out_in,   tx);
                    check_field("pc_out",
                                tx.pc_out,       prev_pc_out_in,      tx);
                    check_field("pc_next",
                                tx.pc_next,      prev_pc_next_in,     tx);
                    check_field("buffer_empty",
                                {31'h0, tx.buffer_empty},
                                {31'h0, prev_buffer_empty_in},        tx);
                    // Combinational fields must track current instr_out
                    check_comb_fields(tx);
                end
                // Update shadow with this cycle's outputs
                sh_instr_out    = tx.instr_out_in;
                sh_pc_out       = tx.pc_out_in;
                sh_pc_next      = tx.pc_next_in;
                sh_buffer_empty = tx.buffer_empty_in;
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
    // RTL: buffer_empty=1, instr_out=0, pc_out=0, pc_next=0
    // ─────────────────────────────────────────────────────────
    function void check_cleared(IfIdRegister_seq_item tx, string cause);
        bit ok = (tx.instr_out    == 32'h0    &&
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
    // ─────────────────────────────────────────────────────────
    function void snapshot_inputs(IfIdRegister_seq_item tx);
        prev_instr_out_in    = tx.instr_out_in;
        prev_pc_out_in       = tx.pc_out_in;
        prev_pc_next_in      = tx.pc_next_in;
        prev_buffer_empty_in = tx.buffer_empty_in;
    endfunction

    // ─────────────────────────────────────────────────────────
    // CLEAR_SHADOW — RTL cleared state
    // buffer_empty=1 (not 0!) is the reset/flush value per RTL
    // ─────────────────────────────────────────────────────────
    function void clear_shadow();
        sh_instr_out    = 32'h0;
        sh_pc_out       = 32'h0;
        sh_pc_next      = 32'h0;
        sh_buffer_empty = 1'b1;    // reset/flush sets buffer_empty=1
        prev_instr_out_in    = '0;
        prev_pc_out_in       = '0;
        prev_pc_next_in      = '0;
        prev_buffer_empty_in = 1'b1;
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
