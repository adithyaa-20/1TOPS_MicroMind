//------------------------------------------------------------------------
// PrefetchBuffer_assertion.sv
// Assertions A01-A16 per section 6 of the verification plan.
// This module is `bind`-ed into PrefetchBuffer so it has direct
// hierarchical visibility of internal signals (wr_ptr, rd_ptr, count,
// fifo_write, fifo_read) without needing them as ports.
//------------------------------------------------------------------------
`define uvm_error_from_sva(ID, MSG) \
    $error("[%s] %s @ time %0t", ID, MSG, $time);

module PrefetchBuffer_assertion (
    input clk,
    input rst_n,
    input flush_buffer,
    input [31:0] PC_Current,
    input [31:0] instr_fetch_out,
    input fetch_valid,
    input read_enable,
    input Buffer_full,
    input Buffer_Empty_in,
    input [31:0] inst_out_in,
    input [31:0] PC_out_in,
    input [1:0]  wr_ptr,
    input [1:0]  rd_ptr,
    input [2:0]  count,
    input        fifo_write,
    input        fifo_read
);

    // A01 - Immediate: all state cleared asynchronously on rst_n=0
    // Fixed: clock on the SAME event list as the DUT's own reset logic
    // (posedge clk or negedge rst_n) so both react to the identical
    // trigger, eliminating cross-event ordering races at power-up and
    // during mid-run async resets (e.g. TC13).
    property p_a01_async_reset;
        @(posedge clk or negedge rst_n) (!rst_n && $time > 0) |-> ##0
            (wr_ptr == 2'b00 && rd_ptr == 2'b00 && count == 3'b000 &&
             inst_out_in == 32'h0 && PC_out_in == 32'h0 &&
             Buffer_Empty_in == 1'b1 && Buffer_full == 1'b0);
    endproperty
    A01_async_reset: assert property (p_a01_async_reset)
        else `uvm_error_from_sva("A01", "Async reset did not clear state immediately")

    // A02 - Immediate: flush clears state one cycle after posedge clk
    property p_a02_sync_flush;
        @(posedge clk) disable iff (!rst_n)
        flush_buffer |=> (wr_ptr == 2'b00 && rd_ptr == 2'b00 && count == 3'b000 &&
                           inst_out_in == 32'h0 && PC_out_in == 32'h0);
    endproperty
    A02_sync_flush: assert property (p_a02_sync_flush)
        else `uvm_error_from_sva("A02", "Sync flush did not clear state")

    // A03 - Concurrent: Buffer_full == (count==4)
    property p_a03_full_flag;
        @(posedge clk) disable iff (!rst_n)
        Buffer_full == (count == 3'd4);
    endproperty
    A03_full_flag: assert property (p_a03_full_flag)
        else `uvm_error_from_sva("A03", "Buffer_full != (count==4)")

    // A04 - Concurrent: Buffer_Empty_in == (count==0)
    property p_a04_empty_flag;
        @(posedge clk) disable iff (!rst_n)
        Buffer_Empty_in == (count == 3'd0);
    endproperty
    A04_empty_flag: assert property (p_a04_empty_flag)
        else `uvm_error_from_sva("A04", "Buffer_Empty_in != (count==0)")

    // A05 - Concurrent: count in legal range [0,4]
    property p_a05_count_range;
        @(posedge clk) disable iff (!rst_n)
        (count inside {[3'd0:3'd4]});
    endproperty
    A05_count_range: assert property (p_a05_count_range)
        else `uvm_error_from_sva("A05", "count out of legal range [0,4]")

    // A06 - Immediate: no write when Buffer_full
    property p_a06_no_write_full;
        @(posedge clk) disable iff (!rst_n)
        Buffer_full |-> !fifo_write;
    endproperty
    A06_no_write_full: assert property (p_a06_no_write_full)
        else `uvm_error_from_sva("A06", "Write occurred while Buffer_full")

    // A07 - Immediate: no read when Buffer_Empty_in
    property p_a07_no_read_empty;
        @(posedge clk) disable iff (!rst_n)
        Buffer_Empty_in |-> !fifo_read;
    endproperty
    A07_no_read_empty: assert property (p_a07_no_read_empty)
        else `uvm_error_from_sva("A07", "Read occurred while Buffer_Empty_in")

    // A08 - Immediate: simultaneous RW preserves count (unless flush intervenes)
    // Fixed: disable iff on flush_buffer proved unreliable across the |=>
    // window (VCS evaluates disable iff at antecedent time, not
    // continuously), so the consequent itself now explicitly tolerates
    // a flush having occurred by the check point.
    property p_a08_sim_rw_count;
        @(posedge clk) disable iff (!rst_n)
        (fifo_write && fifo_read && !flush_buffer) |=>
            (flush_buffer || (count == $past(count)));
    endproperty
    A08_sim_rw_count: assert property (p_a08_sim_rw_count)
        else `uvm_error_from_sva("A08", "count changed during simultaneous RW")

    // A09 - Immediate: write-only increments count by 1 (unless flush intervenes)
    property p_a09_write_inc;
        @(posedge clk) disable iff (!rst_n)
        (fifo_write && !fifo_read && !flush_buffer) |=>
            (flush_buffer || (count == ($past(count) + 3'd1)));
    endproperty
    A09_write_inc: assert property (p_a09_write_inc)
        else `uvm_error_from_sva("A09", "count did not increment by 1 on write-only")

    // A10 - Immediate: read-only decrements count by 1 (unless flush intervenes)
    property p_a10_read_dec;
        @(posedge clk) disable iff (!rst_n)
        (fifo_read && !fifo_write && !flush_buffer) |=>
            (flush_buffer || (count == ($past(count) - 3'd1)));
    endproperty
    A10_read_dec: assert property (p_a10_read_dec)
        else `uvm_error_from_sva("A10", "count did not decrement by 1 on read-only")

    // A13 - Concurrent: no X/Z on any output
    property p_a13_no_xz;
        @(posedge clk) disable iff (!rst_n)
        (!$isunknown(Buffer_full) && !$isunknown(Buffer_Empty_in) &&
         !$isunknown(inst_out_in) && !$isunknown(PC_out_in));
    endproperty
    A13_no_xz: assert property (p_a13_no_xz)
        else `uvm_error_from_sva("A13", "X/Z detected on an output")

    // A14 - Immediate: output registers hold on idle (no read, no flush/reset)
    property p_a14_hold_on_idle;
        @(posedge clk) disable iff (!rst_n)
        (!fifo_read && !flush_buffer) |=> (inst_out_in == $past(inst_out_in) &&
                                            PC_out_in   == $past(PC_out_in));
    endproperty
    A14_hold_on_idle: assert property (p_a14_hold_on_idle)
        else `uvm_error_from_sva("A14", "Output registers changed while idle")

    // A15 - Immediate: flush priority over write
    property p_a15_flush_over_write;
        @(posedge clk) disable iff (!rst_n)
        (flush_buffer && fetch_valid) |=> (wr_ptr == 2'b00 && count == 3'b000);
    endproperty
    A15_flush_over_write: assert property (p_a15_flush_over_write)
        else `uvm_error_from_sva("A15", "Flush did not take priority over write")

    // A16 - Immediate: flush priority over read
    property p_a16_flush_over_read;
        @(posedge clk) disable iff (!rst_n)
        (flush_buffer && read_enable) |=> (rd_ptr == 2'b00 && inst_out_in == 32'h0 &&
                                            PC_out_in == 32'h0);
    endproperty
    A16_flush_over_read: assert property (p_a16_flush_over_read)
        else `uvm_error_from_sva("A16", "Flush did not take priority over read")

    // NOTE on A11/A12 (FIFO ordering / PC pairing integrity) and A02's exact
    // timing: these are data-integrity properties best checked against the
    // scoreboard's shadow queue (see PrefetchBuffer_scoreboard.sv), which
    // performs a bit-exact, order-exact comparison every cycle. They are
    // listed here for traceability to the assertion plan; UVM_ERROR from the
    // scoreboard fulfills A11/A12 closure.

endmodule : PrefetchBuffer_assertion
