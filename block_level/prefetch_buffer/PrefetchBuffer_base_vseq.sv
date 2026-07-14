//------------------------------------------------------------------------
// PrefetchBuffer_base_vseq.sv
// Base virtual sequence. Provides helper tasks used by all 41 test-plan
// virtual sequences (TC01-TC41). rst_n and flush_buffer are driven
// directly through the virtual interface since neither belongs to an
// agent (per test plan section 2: only Fetch and Decode are agents).
//------------------------------------------------------------------------
class PrefetchBuffer_base_vseq extends uvm_sequence;

    `uvm_object_utils(PrefetchBuffer_base_vseq)
    `uvm_declare_p_sequencer(PrefetchBuffer_vseqr)

    function new(string name = "PrefetchBuffer_base_vseq");
        super.new(name);
    endfunction

    virtual task pre_body();
        // Idle both agents and hold reset asserted until body() starts.
        p_sequencer.vif.rst_n        = 1'b0;
        p_sequencer.vif.flush_buffer = 1'b0;
    endtask

    // ---- Direct pin control (no agent owns these) ----

    task do_reset(int unsigned cycles = 5);
        @(negedge p_sequencer.vif.clk);
        p_sequencer.vif.rst_n = 1'b0;
        repeat (cycles) @(negedge p_sequencer.vif.clk);
        p_sequencer.vif.rst_n = 1'b1;
        @(negedge p_sequencer.vif.clk);
    endtask

    task do_flush(int unsigned cycles = 1);
    	@(posedge p_sequencer.vif.clk);
    	p_sequencer.vif.flush_buffer <= 1'b1;
    	repeat (cycles) @(posedge p_sequencer.vif.clk);
    	p_sequencer.vif.flush_buffer <= 1'b0;
    endtask

    // ---- Fetch-side wrappers ----

    task do_write(int unsigned n, bit use_pattern = 0, bit [1:0] pattern = 0,
                  bit [31:0] base_instr = 32'h0000_0001,
                  bit [31:0] base_pc    = 32'h0000_1000,
                  bit [31:0] pc_step    = 32'h0000_0004);
        PrefetchBuffer_fetch_write_seq s;
        if (n == 0) return;
        s = PrefetchBuffer_fetch_write_seq::type_id::create("s");
        s.num_writes        = n;
        s.use_fixed_pattern = use_pattern;
        s.fixed_pattern     = pattern;
        s.base_instr        = base_instr;
        s.base_pc           = base_pc;
        s.pc_step           = pc_step;
        s.start(p_sequencer.fetch_sqr);
    endtask

    task do_fetch_idle(int unsigned n);
        PrefetchBuffer_fetch_idle_seq s;
        if (n == 0) return;
        s = PrefetchBuffer_fetch_idle_seq::type_id::create("s");
        s.num_cycles = n;
        s.start(p_sequencer.fetch_sqr);
    endtask

    task do_fetch_random(int unsigned n);
        PrefetchBuffer_fetch_random_seq s = PrefetchBuffer_fetch_random_seq::type_id::create("s");
        s.num_cycles = n;
        s.start(p_sequencer.fetch_sqr);
    endtask

    task do_fetch_crand(int unsigned n, int unsigned valid_pct);
        PrefetchBuffer_fetch_crand_seq s = PrefetchBuffer_fetch_crand_seq::type_id::create("s");
        s.num_cycles = n;
        s.valid_pct  = valid_pct;
        s.start(p_sequencer.fetch_sqr);
    endtask

    // ---- Decode-side wrappers ----

    task do_read(int unsigned n);
        PrefetchBuffer_decode_read_seq s;
        if (n == 0) return;
        s = PrefetchBuffer_decode_read_seq::type_id::create("s");
        s.num_reads = n;
        s.start(p_sequencer.decode_sqr);
    endtask

    task do_decode_idle(int unsigned n);
        PrefetchBuffer_decode_idle_seq s;
        if (n == 0) return;
        s = PrefetchBuffer_decode_idle_seq::type_id::create("s");
        s.num_cycles = n;
        s.start(p_sequencer.decode_sqr);
    endtask

    task do_decode_random(int unsigned n);
        PrefetchBuffer_decode_random_seq s = PrefetchBuffer_decode_random_seq::type_id::create("s");
        s.num_cycles = n;
        s.start(p_sequencer.decode_sqr);
    endtask

    task do_decode_crand(int unsigned n, int unsigned read_pct);
        PrefetchBuffer_decode_crand_seq s = PrefetchBuffer_decode_crand_seq::type_id::create("s");
        s.num_cycles = n;
        s.read_pct   = read_pct;
        s.start(p_sequencer.decode_sqr);
    endtask

    // ---- Combined helpers ----

    // Run n_write writes and n_read reads over the same wall-clock window,
    // padding the shorter side with idle cycles so both drivers stay fed.
    task parallel_write_read(int unsigned n_write, int unsigned n_read);
        int unsigned total = (n_write > n_read) ? n_write : n_read;
        fork
            begin do_write(n_write); do_fetch_idle(total - n_write); end
            begin do_read(n_read);   do_decode_idle(total - n_read); end
        join
    endtask

    task parallel_random(int unsigned n_cycles);
        fork
            do_fetch_random(n_cycles);
            do_decode_random(n_cycles);
        join
    endtask

    task parallel_crand(int unsigned n_cycles, int unsigned valid_pct, int unsigned read_pct);
        fork
            do_fetch_crand(n_cycles, valid_pct);
            do_decode_crand(n_cycles, read_pct);
        join
    endtask

    // Randomly pulses flush_buffer with the given percent probability each
    // cycle, for n_cycles, while fetch/decode run constrained-random traffic.
    task random_flush_traffic(int unsigned n_cycles, int unsigned flush_pct,
                               int unsigned valid_pct = 70, int unsigned read_pct = 70);
        fork
            do_fetch_crand(n_cycles, valid_pct);
            do_decode_crand(n_cycles, read_pct);
            begin
                repeat (n_cycles) begin
                    @(posedge p_sequencer.vif.clk);
                    if ($urandom_range(0,99) < flush_pct)
                        p_sequencer.vif.flush_buffer = 1'b1;
                    else
                        p_sequencer.vif.flush_buffer = 1'b0;
                end
                p_sequencer.vif.flush_buffer = 1'b0;
            end
        join
    endtask

endclass : PrefetchBuffer_base_vseq
