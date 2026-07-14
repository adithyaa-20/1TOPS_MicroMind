//------------------------------------------------------------------------
// PrefetchBuffer_coverage.sv
// Functional coverage: 6 covergroups (CG1-CG6) per section 7.2 of the
// verification plan. Sampled once per cycle from the monitor's txn.
//------------------------------------------------------------------------
class PrefetchBuffer_coverage extends uvm_subscriber #(PrefetchBuffer_txn);

    `uvm_component_utils(PrefetchBuffer_coverage)

    PrefetchBuffer_txn txn;

    // Locals sampled into the covergroups
    bit [2:0] cp_count_val;
    bit [1:0] cp_op_val;      // {fetch_valid&&!full, read_enable&&!empty} -> {write,read}
    bit [2:0] cp_flush_count; // occupancy at moment of flush
    bit       flush_seen;
    bit       wr_wrap_seen;
    bit       rd_wrap_seen;
    bit [1:0] prev_wr_ptr, prev_rd_ptr;
    bit       prev_full, prev_empty;
    bit [1:0] cp_flags_val;   // 0=full_deassert,1=full_assert,2=empty_deassert,3=empty_assert (event-coded)
    bit       flags_event_valid;
    bit [1:0] cp_pattern_val; // 0=all_zero,1=all_ones,2=alternating,3=random

    covergroup cg1_fifo_level;
        cp_count: coverpoint cp_count_val {
            bins empty    = {0};
            bins partial_1 = {1};
            bins partial_2 = {2};
            bins partial_3 = {3};
            bins full     = {4};
        }
    endgroup

    covergroup cg2_op_vs_level;
    cp_count: coverpoint cp_count_val {
        bins empty    = {0};
        bins partial_1 = {1};
        bins partial_2 = {2};
        bins partial_3 = {3};
        bins full     = {4};
    }
    cp_op: coverpoint cp_op_val {
        bins idle     = {2'b00};
        bins read_only  = {2'b01};
        bins write_only = {2'b10};
        bins sim_rw     = {2'b11};
    }
    cross cp_count, cp_op {
        ignore_bins full_write  = binsof(cp_count) intersect {4} && binsof(cp_op) intersect {2'b10, 2'b11};
        ignore_bins empty_read  = binsof(cp_count) intersect {0} && binsof(cp_op) intersect {2'b01, 2'b11};
    }
   endgroup

    covergroup cg3_flush;
        cp_flush: coverpoint cp_flush_count iff (flush_seen) {
            bins flush_empty    = {0};
            bins flush_partial_1 = {1};
            bins flush_partial_2 = {2};
            bins flush_partial_3 = {3};
            bins flush_full     = {4};
        }
    endgroup

    covergroup cg4_ptr_wrap;
        cp_wr_wrap: coverpoint wr_wrap_seen { bins wr_wrap = {1}; }
        cp_rd_wrap: coverpoint rd_wrap_seen { bins rd_wrap = {1}; }
    endgroup

    covergroup cg5_flags;
    cp_flags: coverpoint cp_flags_val iff (flags_event_valid) {
        bins full_assert    = {0};
        bins full_deassert  = {1};
        bins empty_assert   = {2};
        bins empty_deassert = {3};
    }
    cp_op: coverpoint cp_op_val {
        bins idle       = {2'b00};
        bins read_only  = {2'b01};
        bins write_only = {2'b10};
        bins sim_rw     = {2'b11};
    }
    cross cp_flags, cp_op {
        ignore_bins full_assert_write = binsof(cp_flags) intersect {0} && binsof(cp_op) intersect {2'b10, 2'b11};
        ignore_bins empty_assert_read = binsof(cp_flags) intersect {2} && binsof(cp_op) intersect {2'b01, 2'b11};
    }
endgroup

    covergroup cg6_data_pattern;
    cp_pattern: coverpoint cp_pattern_val {
        bins all_zero    = {0};
        bins all_ones    = {1};
        bins alternating = {2};
        bins random      = {3};
    }
    cp_count: coverpoint cp_count_val {
        bins empty    = {0};
        bins partial_1 = {1};
        bins partial_2 = {2};
        bins partial_3 = {3};
        ignore_bins full_never_written = {4};  // count==4 can never be sampled here; CG6 only samples on a write, and writes are blocked when full
    }
    cross cp_pattern, cp_count {
        ignore_bins full_never_written = binsof(cp_count) intersect {4};
    }
endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg1_fifo_level  = new();
        cg2_op_vs_level = new();
        cg3_flush       = new();
        cg4_ptr_wrap    = new();
        cg5_flags       = new();
        cg6_data_pattern= new();
    endfunction

    function void write(PrefetchBuffer_txn t);
        bit fifo_write, fifo_read;

        if (!t.rst_n) begin
            prev_wr_ptr = t.wr_ptr;
            prev_rd_ptr = t.rd_ptr;
            prev_full   = t.Buffer_full;
            prev_empty  = t.Buffer_Empty_in;
            return;
        end

        fifo_write = t.fetch_valid  && !t.Buffer_full;
        fifo_read  = t.read_enable  && !t.Buffer_Empty_in;

        cp_count_val = t.count;
        cp_op_val    = {fifo_write, fifo_read};

        // CG3: sample occupancy at the moment flush is asserted
        flush_seen = t.flush_buffer;
        if (flush_seen) cp_flush_count = t.count;

        // CG4: pointer wrap detection (3 -> 0)
        wr_wrap_seen = (prev_wr_ptr == 2'd3) && (t.wr_ptr == 2'd0) && (t.wr_ptr != prev_wr_ptr);
        rd_wrap_seen = (prev_rd_ptr == 2'd3) && (t.rd_ptr == 2'd0) && (t.rd_ptr != prev_rd_ptr);

        // CG5: flag edge transitions
        flags_event_valid = 0;
        if (t.Buffer_full && !prev_full)      begin cp_flags_val = 0; flags_event_valid = 1; end
        else if (!t.Buffer_full && prev_full) begin cp_flags_val = 1; flags_event_valid = 1; end
        else if (t.Buffer_Empty_in && !prev_empty)  begin cp_flags_val = 2; flags_event_valid = 1; end
        else if (!t.Buffer_Empty_in && prev_empty)  begin cp_flags_val = 3; flags_event_valid = 1; end

        // CG6: data pattern classification of instr_fetch_out on a write
        if (fifo_write) begin
            if (t.instr_fetch_out == 32'h0000_0000)      cp_pattern_val = 0;
            else if (t.instr_fetch_out == 32'hFFFF_FFFF) cp_pattern_val = 1;
            else if (t.instr_fetch_out == 32'hAAAA_AAAA || t.instr_fetch_out == 32'h5555_5555)
                                                          cp_pattern_val = 2;
            else                                          cp_pattern_val = 3;
            cg6_data_pattern.sample();
        end

        cg1_fifo_level.sample();
        cg2_op_vs_level.sample();
        cg3_flush.sample();
        cg4_ptr_wrap.sample();
        cg5_flags.sample();

        prev_wr_ptr = t.wr_ptr;
        prev_rd_ptr = t.rd_ptr;
        prev_full   = t.Buffer_full;
        prev_empty  = t.Buffer_Empty_in;
    endfunction

endclass : PrefetchBuffer_coverage
