`ifndef PC_SCOREBOARD_SV
`define PC_SCOREBOARD_SV

// ============================================================
// FILE    : pc_scoreboard.sv
// PURPOSE : PC scoreboard — extends riscv_base_scoreboard
//           FIX: Added reset_state() function to re-sync
//                ref_pc to 0 between test cases, preventing
//                cascading failures from TC08 onward.
// ============================================================

class pc_scoreboard extends riscv_base_scoreboard #(pc_seq_item);

    // ── REFERENCE MODEL STATE ────────────────────────────────
    bit [31:0] ref_pc;     // Software model of the PC register

    // ── PASS/FAIL COUNTERS ───────────────────────────────────
    int unsigned pc_next_pass;
    int unsigned pc_next_fail;
    int unsigned xz_count;

    `uvm_component_utils(pc_scoreboard)

    function new(string name="pc_scoreboard", uvm_component parent=null);
        super.new(name, parent);
        ref_pc       = 32'h00000000;
        pc_next_pass = 0;
        pc_next_fail = 0;
        xz_count     = 0;
    endfunction

    // ── RESET STATE — call between test cases ────────────────
    // FIX: Resets ref_pc to 0 so the reference model stays
    // in sync with the DUT at the start of each new TC.
    // Call this from pc_tests.sv before starting each sequence:
    //   env.sbd.reset_state();
    virtual function void reset_state();
        ref_pc = 32'h00000000;
        `uvm_info("PC_SBD","Scoreboard ref_pc reset to 0x0 for new TC",UVM_MEDIUM)
    endfunction

    // ── GOLDEN MODEL ─────────────────────────────────────────
    // Returns the expected pc_current for THIS transaction,
    // then updates ref_pc for the NEXT transaction.
    virtual function bit [`DATA_WIDTH-1:0] golden_model(pc_seq_item tx);
        bit [31:0] current_expected;
        bit        freeze;

        // 1. Expected value for this transaction is current ref_pc
        current_expected = ref_pc;

        // 2. Update ref_pc for next transaction based on current inputs
        freeze = tx.pc_freeze_in | tx.buf_full_in;

        if (tx.rst_in) begin
            ref_pc = 32'h00000000;
        end
        else if (freeze) begin
            ref_pc = ref_pc;          // Hold — no change
        end
        else begin
            case (tx.pc_src_in)
                3'b000:  ref_pc = ref_pc + 32'd4;   // Sequential: PC+4
                3'b001:  ref_pc = tx.pc_target_in;  // Branch
                3'b010:  ref_pc = tx.jalr_pc_in;    // JALR
                3'b011:  ref_pc = tx.mret_pc_in;    // MRET
                3'b100:  ref_pc = tx.trap_pc_in;    // Trap
                default: ref_pc = ref_pc + 32'd4;
            endcase
        end

        return current_expected;
    endfunction

    // ── RUN PHASE ────────────────────────────────────────────
    task run_phase(uvm_phase phase);
        pc_seq_item tx;
        forever begin
            wait(txQ.size() != 0);
            tx = txQ.pop_front();

            if (tx.trans_type == "UNDEFINED") begin
                skip_count++;
                continue;
            end

            // CHECK 1: pc_current vs golden model
            tx.expected = golden_model(tx);
            check_result(tx);

            // CHECK 2: pc_next combinational adder sanity
            check_pc_next(tx);

            // CHECK 3: X/Z stability
            check_no_xz(tx);
        end
    endtask

    // ── PC_NEXT CHECK — combinational adder must always be PC+4
    function void check_pc_next(pc_seq_item tx);
        bit [31:0] expected_next = tx.pc_current_out + 32'd4;
        if (tx.pc_next_out === expected_next)
            pc_next_pass++;
        else begin
            pc_next_fail++;
            `uvm_error("PC_NEXT_FAIL",
                $sformatf("pc_next mismatch: Got=0x%08h Exp=0x%08h",
                tx.pc_next_out, expected_next))
        end
    endfunction

    // ── X/Z CHECK ────────────────────────────────────────────
    function void check_no_xz(pc_seq_item tx);
        if ($isunknown(tx.pc_current_out) || $isunknown(tx.pc_next_out)) begin
            xz_count++;
            `uvm_error("XZ_DETECT","X/Z detected on PC outputs")
        end
    endfunction

    // ── REPORT PHASE ─────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("PC_SBD_REPORT",
            $sformatf("\npc_next  — Pass: %0d | Fail: %0d\nX/Z events : %0d",
            pc_next_pass, pc_next_fail, xz_count), UVM_LOW)
    endfunction

endclass

`endif
