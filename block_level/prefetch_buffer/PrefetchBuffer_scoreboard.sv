//------------------------------------------------------------------------
// PrefetchBuffer_scoreboard.sv
// Reference model: software queue of {instruction[31:0], pc[31:0]} pairs.
//
// Timing note: the driver drives fetch/decode inputs on posedge clk and
// holds them for a full cycle; the monitor samples on negedge clk, half
// a cycle later. Because of this, a txn sampled at negedge N carries:
//   - "inputs"  that are about to be consumed by the DUT's NEXT posedge
//   - "outputs" that are the registered RESULT of the PREVIOUS posedge,
//     i.e. they reflect the inputs held during the PREVIOUS txn.
// The scoreboard therefore keeps the previous txn's inputs and predicts
// the CURRENT txn's outputs from them (one-txn latency), except for
// asynchronous reset which takes effect immediately.
//------------------------------------------------------------------------
class PrefetchBuffer_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(PrefetchBuffer_scoreboard)

    uvm_analysis_imp #(PrefetchBuffer_txn, PrefetchBuffer_scoreboard) sb_imp;

    // Reference model state
    typedef struct {
        bit [31:0] instr;
        bit [31:0] pc;
    } entry_t;

    entry_t model_q[$];
    int     sw_count;
    bit [31:0] expected_inst_out;
    bit [31:0] expected_pc_out;
    bit        model_valid; // becomes 1 after the first sampled txn

    // Previous cycle's inputs, used to predict current cycle's outputs
    bit        prev_rst_n;
    bit        prev_flush_buffer;
    bit        prev_fetch_valid;
    bit [31:0] prev_instr_fetch_out;
    bit [31:0] prev_PC_Current;
    bit        prev_read_enable;

    int unsigned num_checks;
    int unsigned num_errors;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        sb_imp = new("sb_imp", this);
    endfunction

    function void reset_model();
        model_q.delete();
        sw_count          = 0;
        expected_inst_out = 32'h0;
        expected_pc_out   = 32'h0;
    endfunction

    function void write(PrefetchBuffer_txn t);

        bit exp_full, exp_empty;
        bit err;

        num_checks++;
        err = 0;

        // ---- Asynchronous reset: takes effect immediately on this txn ----
        if (!t.rst_n) begin
            reset_model();
            if (t.Buffer_full != 1'b0)      begin err = 1; `uvm_error("SB", "Buffer_full!=0 under reset") end
            if (t.Buffer_Empty_in != 1'b1)  begin err = 1; `uvm_error("SB", "Buffer_Empty_in!=1 under reset") end
            if (t.inst_out_in != 32'h0)     begin err = 1; `uvm_error("SB", "inst_out_in!=0 under reset") end
            if (t.PC_out_in != 32'h0)       begin err = 1; `uvm_error("SB", "PC_out_in!=0 under reset") end
        end
        else if (!model_valid) begin
            // First valid txn after startup - just seed prev_* without checking
            reset_model();
        end
        else begin
            // ---- Predict this txn's outputs from PREVIOUS txn's inputs ----
            if (prev_flush_buffer) begin
                // Flush takes priority over write/read (TC30/TC31, A15/A16)
                reset_model();
            end
            else begin
                bit sw_write, sw_read;
                sw_write = prev_fetch_valid  && (sw_count != 4);
                sw_read  = prev_read_enable  && (sw_count != 0);

                if (sw_write) begin
                    entry_t e;
                    e.instr = prev_instr_fetch_out;
                    e.pc    = prev_PC_Current;
                    model_q.push_back(e);
                end
                if (sw_read) begin
                    entry_t e;
                    e = model_q.pop_front();
                    expected_inst_out = e.instr;
                    expected_pc_out   = e.pc;
                end
                if (sw_write && !sw_read) sw_count++;
                else if (sw_read && !sw_write) sw_count--;
                // 2'b11 and 2'b00: sw_count unchanged
            end

            exp_full  = (sw_count == 4);
            exp_empty = (sw_count == 0);

            if (t.Buffer_full != exp_full) begin
                err = 1;
                `uvm_error("SB", $sformatf("Buffer_full mismatch: exp=%0b act=%0b sw_count=%0d",
                                           exp_full, t.Buffer_full, sw_count))
            end
            if (t.Buffer_Empty_in != exp_empty) begin
                err = 1;
                `uvm_error("SB", $sformatf("Buffer_Empty_in mismatch: exp=%0b act=%0b sw_count=%0d",
                                           exp_empty, t.Buffer_Empty_in, sw_count))
            end
            if (t.inst_out_in !== expected_inst_out) begin
                err = 1;
                `uvm_error("SB", $sformatf("inst_out_in mismatch: exp=0x%08h act=0x%08h",
                                           expected_inst_out, t.inst_out_in))
            end
            if (t.PC_out_in !== expected_pc_out) begin
                err = 1;
                `uvm_error("SB", $sformatf("PC_out_in mismatch: exp=0x%08h act=0x%08h",
                                           expected_pc_out, t.PC_out_in))
            end
            if (t.count !== sw_count[2:0]) begin
                err = 1;
                `uvm_error("SB", $sformatf("count mismatch: exp=%0d act=%0d", sw_count, t.count))
            end

            // X/Z checks (A13)
            if ($isunknown(t.Buffer_full) || $isunknown(t.Buffer_Empty_in) ||
                $isunknown(t.inst_out_in) || $isunknown(t.PC_out_in)) begin
                err = 1;
                `uvm_error("SB", "X/Z detected on a DUT output")
            end
        end

        if (err) num_errors++;

        // ---- Latch current cycle's inputs as "previous" for next compare ----
        prev_rst_n           = t.rst_n;
        prev_flush_buffer    = t.flush_buffer;
        prev_fetch_valid     = t.fetch_valid;
        prev_instr_fetch_out = t.instr_fetch_out;
        prev_PC_Current      = t.PC_Current;
        prev_read_enable     = t.read_enable;
        model_valid          = 1'b1;

    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf("Scoreboard checks=%0d errors=%0d", num_checks, num_errors),
                  UVM_LOW)
    endfunction

endclass : PrefetchBuffer_scoreboard
