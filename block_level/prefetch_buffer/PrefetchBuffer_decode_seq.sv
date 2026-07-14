//------------------------------------------------------------------------
// PrefetchBuffer_decode_seq.sv
// Reusable decode-side sequences. Virtual sequences compose these to
// build all 41 test-plan scenarios.
//------------------------------------------------------------------------

// Drive read_enable=0 for N cycles
class PrefetchBuffer_decode_idle_seq extends uvm_sequence #(PrefetchBuffer_decode_seq_item);
    `uvm_object_utils(PrefetchBuffer_decode_idle_seq)
    int unsigned num_cycles = 1;

    function new(string name = "PrefetchBuffer_decode_idle_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_cycles) begin
            req = PrefetchBuffer_decode_seq_item::type_id::create("req");
            start_item(req);
            req.read_enable = 0;
            finish_item(req);
        end
    endtask
endclass : PrefetchBuffer_decode_idle_seq


// Drive read_enable=1 for exactly num_reads cycles
class PrefetchBuffer_decode_read_seq extends uvm_sequence #(PrefetchBuffer_decode_seq_item);
    `uvm_object_utils(PrefetchBuffer_decode_read_seq)
    int unsigned num_reads = 1;

    function new(string name = "PrefetchBuffer_decode_read_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_reads) begin
            req = PrefetchBuffer_decode_seq_item::type_id::create("req");
            start_item(req);
            req.read_enable = 1;
            finish_item(req);
        end
    endtask
endclass : PrefetchBuffer_decode_read_seq


// Fully random unconstrained decode traffic for N cycles
class PrefetchBuffer_decode_random_seq extends uvm_sequence #(PrefetchBuffer_decode_seq_item);
    `uvm_object_utils(PrefetchBuffer_decode_random_seq)
    int unsigned num_cycles = 1000;

    function new(string name = "PrefetchBuffer_decode_random_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_cycles) begin
            req = PrefetchBuffer_decode_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_error("SEQ", "decode random randomize failed")
            finish_item(req);
        end
    endtask
endclass : PrefetchBuffer_decode_random_seq


// Constrained random with an explicit read_enable probability
class PrefetchBuffer_decode_crand_seq extends uvm_sequence #(PrefetchBuffer_decode_seq_item);
    `uvm_object_utils(PrefetchBuffer_decode_crand_seq)
    int unsigned num_cycles = 10;
    int unsigned read_pct   = 100; // 0-100

    function new(string name = "PrefetchBuffer_decode_crand_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_cycles) begin
            req = PrefetchBuffer_decode_seq_item::type_id::create("req");
            start_item(req);
            if (!(req.randomize() with { read_enable dist {1 := read_pct, 0 := (100-read_pct)}; }))
                `uvm_error("SEQ", "decode crand randomize failed")
            finish_item(req);
        end
    endtask
endclass : PrefetchBuffer_decode_crand_seq

