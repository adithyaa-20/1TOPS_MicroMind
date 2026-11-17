//------------------------------------------------------------------------
// PrefetchBuffer_scoreboard.sv
// Reference model: software queue of {instruction[31:0], pc[31:0]} pairs.
//
// FWFT (First-Word-Fall-Through) timing note: inst_out_in/PC_out_in are
// COMBINATIONAL reads of inst_fifo[rd_ptr]/pc_fifo[rd_ptr]. They are only
// meaningful when Buffer_Empty_in==0. count/Buffer_full/Buffer_Empty_in
// are still registered/pointer-derived, so they retain the original
// one-cycle "predict this txn's state from the PREVIOUS txn's inputs"
// model. inst_out_in/PC_out_in are compared directly against the current
// model queue's head - not delayed - and only when non-empty.
//------------------------------------------------------------------------
class PrefetchBuffer_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(PrefetchBuffer_scoreboard)

    uvm_analysis_imp #(PrefetchBuffer_txn, PrefetchBuffer_scoreboard) sb_imp;

    typedef struct {
        bit [31:0] instr;
        bit [31:0] pc;
    } entry_t;

    entry_t model_q[$];
    int     sw_count;
    bit     model_valid;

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
        sw_count = 0;
    endfunction

    function void write(PrefetchBuffer_txn t);

        bit exp_full, exp_empty;
        bit err;

        num_checks++;
        err = 0;

        if (!t.rst_n) begin
            reset_model();
            if (t.Buffer_full != 1'b0)      begin err = 1; `uvm_error("SB", "Buffer_full!=0 under reset") end
            if (t.Buffer_Empty_in != 1'b1)  begin err = 1; `uvm_error("SB", "Buffer_Empty_in!=1 under reset") end
        end
        else if (!model_valid) begin
            reset_model();
        end
        else begin
            if (prev_flush_buffer) begin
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
                    void'(model_q.pop_front());
                end
                if (sw_write && !sw_read) sw_count++;
                else if (sw_read && !sw_write) sw_count--;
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

            if (!exp_empty) begin
                entry_t head = model_q[0];
                if (t.inst_out_in !== head.instr) begin
                    err = 1;
                    `uvm_error("SB", $sformatf("inst_out_in mismatch: exp=0x%08h act=0x%08h",
                                               head.instr, t.inst_out_in))
                end
                if (t.PC_out_in !== head.pc) begin
                    err = 1;
                    `uvm_error("SB", $sformatf("PC_out_in mismatch: exp=0x%08h act=0x%08h",
                                               head.pc, t.PC_out_in))
                end
            end

            if (t.count !== sw_count[2:0]) begin
                err = 1;
                `uvm_error("SB", $sformatf("count mismatch: exp=%0d act=%0d", sw_count, t.count))
            end

            if ($isunknown(t.Buffer_full) || $isunknown(t.Buffer_Empty_in)) begin
                err = 1;
                `uvm_error("SB", "X/Z detected on a DUT output")
            end
        end

        if (err) num_errors++;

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
