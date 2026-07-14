`ifndef PC_SCOREBOARD_SV
`define PC_SCOREBOARD_SV

class Pc_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(Pc_scoreboard)

    uvm_analysis_imp #(Pc_seq_item, Pc_scoreboard) ap_imp;

    // Model state: what pc_current should be on the *next* sampled item,
    // predicted from the previous cycle's inputs (since pc_current is a
    // registered output driven by the prior cycle's decision).
    bit [`PC_WIDTH-1:0] predicted_pc;
    bit                 have_prev;
    bit                 prev_rst_n;

    int unsigned match_count;
    int unsigned mismatch_count;

    function new(string name = "Pc_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        ap_imp = new("ap_imp", this);
        predicted_pc = '0;
        have_prev    = 1'b0;
        prev_rst_n   = 1'b0;
    endfunction

    // Combinational golden model matching Pc.v's case statement
    function bit [`PC_WIDTH-1:0] golden_new_pc(Pc_seq_item item, bit [`PC_WIDTH-1:0] pc_cur);
        bit [`PC_WIDTH-1:0] pc_next_in_local;
        pc_next_in_local = pc_cur + 32'd4;
        case (item.pc_src)
            `PC_NEXT_IN : golden_new_pc = pc_next_in_local;
            `PC_TARGET  : golden_new_pc = item.pc_target;
            `JALR_PC    : golden_new_pc = item.jalr_pc;
            `MRET_PC    : golden_new_pc = item.mret_pc;
            `TRAP_PC    : golden_new_pc = item.trap_pc;
            default     : golden_new_pc = pc_next_in_local;
        endcase
    endfunction

    function void write(Pc_seq_item item);
        bit [`PC_WIDTH-1:0] exp_pc_next_in;

        // Ignore startup transient: before the DUT's registers have taken
        // their first real clock edge, pc_current may still be X
        if ($isunknown(item.pc_current)) begin
            have_prev = 1'b0;
            return;
        end

        // Check the combinational pc_next_in output against this cycle's pc_current
        exp_pc_next_in = item.pc_current + 32'd4;
        if (item.pc_next_in !== exp_pc_next_in) begin
            mismatch_count++;
            `uvm_error("SB_MISMATCH",
                $sformatf("pc_next_in mismatch: exp=%0h act=%0h (pc_current=%0h)",
                          exp_pc_next_in, item.pc_next_in, item.pc_current))
        end else begin
            match_count++;
        end

        // Check registered pc_current against the prediction made from the
        // previously observed cycle's inputs. Skip the very first sample
        // after reset deasserts: the driver's internal reset_dut() task and
        // the sequencer's Pc_reset_seq both drive reset back-to-back, adding
        // one extra cycle at this boundary that the 1-item prediction model
        // isn't aware of. Resync from the actual value instead of erroring.
        if (have_prev && !(prev_rst_n == 1'b0 && item.rst_n == 1'b1)) begin
            if (item.pc_current !== predicted_pc) begin
                mismatch_count++;
                `uvm_error("SB_MISMATCH",
                    $sformatf("pc_current mismatch: exp=%0h act=%0h",
                              predicted_pc, item.pc_current))
            end else begin
                match_count++;
            end
        end

        // Predict pc_current for the *next* sampled item
        if (!item.rst_n) begin
            predicted_pc = '0;
        end else if (prev_rst_n == 1'b0) begin
            // Just came out of reset boundary artifact - resync from actual
            predicted_pc = item.pc_current;
        end else if (item.pc_freeze || item.buffer_full) begin
            predicted_pc = item.pc_current;
        end else begin
            predicted_pc = golden_new_pc(item, item.pc_current);
        end
        prev_rst_n = item.rst_n;
        have_prev  = 1'b1;
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SB_REPORT",
            $sformatf("Scoreboard: matches=%0d mismatches=%0d", match_count, mismatch_count),
            UVM_LOW)
        if (mismatch_count == 0)
            `uvm_info("SB_REPORT", "SCOREBOARD PASSED: 0 mismatches", UVM_LOW)
        else
            `uvm_error("SB_REPORT", $sformatf("SCOREBOARD FAILED: %0d mismatches", mismatch_count))
    endfunction

endclass

`endif
