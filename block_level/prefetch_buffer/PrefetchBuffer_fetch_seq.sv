//------------------------------------------------------------------------
// PrefetchBuffer_fetch_seq.sv
// Reusable fetch-side sequences. Virtual sequences compose these to
// build all 41 test-plan scenarios.
//------------------------------------------------------------------------

// Drive fetch_valid=0 for N cycles
class PrefetchBuffer_fetch_idle_seq extends uvm_sequence #(PrefetchBuffer_fetch_seq_item);
    `uvm_object_utils(PrefetchBuffer_fetch_idle_seq)
    int unsigned num_cycles = 1;

    function new(string name = "PrefetchBuffer_fetch_idle_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_cycles) begin
            req = PrefetchBuffer_fetch_seq_item::type_id::create("req");
            start_item(req);
            req.fetch_valid = 0;
            req.instr_fetch_out = 32'h0;
            req.PC_Current = 32'h0;
            finish_item(req);
        end
    endtask
endclass : PrefetchBuffer_fetch_idle_seq


// Drive exactly num_writes single writes, valid=1 each cycle.
// instr/pc optionally supplied via queues; otherwise incrementing pattern.
class PrefetchBuffer_fetch_write_seq extends uvm_sequence #(PrefetchBuffer_fetch_seq_item);
    `uvm_object_utils(PrefetchBuffer_fetch_write_seq)

    int unsigned num_writes  = 1;
    bit [31:0]   base_instr  = 32'h0000_0001;
    bit [31:0]   base_pc     = 32'h0000_1000;
    bit [31:0]   pc_step     = 32'h0000_0004;
    bit [1:0]    fixed_pattern = 2'd0; // 0=incrementing/random, 1=all_zero, 2=all_ones, 3=alternating
    bit          use_fixed_pattern = 0;

    function new(string name = "PrefetchBuffer_fetch_write_seq");
        super.new(name);
    endfunction

    task body();
        for (int i = 0; i < num_writes; i++) begin
            req = PrefetchBuffer_fetch_seq_item::type_id::create("req");
            start_item(req);
            req.fetch_valid = 1;
            if (use_fixed_pattern) begin
                case (fixed_pattern)
                    2'd1: req.instr_fetch_out = 32'h0000_0000;
                    2'd2: req.instr_fetch_out = 32'hFFFF_FFFF;
                    2'd3: req.instr_fetch_out = (i[0]) ? 32'h5555_5555 : 32'hAAAA_AAAA;
                    default: req.instr_fetch_out = base_instr + i;
                endcase
            end else begin
                req.instr_fetch_out = base_instr + i;
            end
            req.PC_Current = base_pc + (i * pc_step);
            finish_item(req);
        end
    endtask
endclass : PrefetchBuffer_fetch_write_seq


// Fully random unconstrained fetch traffic for N cycles
class PrefetchBuffer_fetch_random_seq extends uvm_sequence #(PrefetchBuffer_fetch_seq_item);
    `uvm_object_utils(PrefetchBuffer_fetch_random_seq)
    int unsigned num_cycles = 1000;

    function new(string name = "PrefetchBuffer_fetch_random_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_cycles) begin
            req = PrefetchBuffer_fetch_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize())
                `uvm_error("SEQ", "fetch random randomize failed")
            finish_item(req);
        end
    endtask
endclass : PrefetchBuffer_fetch_random_seq


// Constrained random with an explicit fetch_valid probability, held for
// num_cycles cycles. Useful for burst / steady-state / backpressure tests.
class PrefetchBuffer_fetch_crand_seq extends uvm_sequence #(PrefetchBuffer_fetch_seq_item);
    `uvm_object_utils(PrefetchBuffer_fetch_crand_seq)
    int unsigned num_cycles    = 10;
    int unsigned valid_pct     = 100; // 0-100

    function new(string name = "PrefetchBuffer_fetch_crand_seq");
        super.new(name);
    endfunction

    task body();
        repeat (num_cycles) begin
            req = PrefetchBuffer_fetch_seq_item::type_id::create("req");
            start_item(req);
            if (!(req.randomize() with { fetch_valid dist {1 := valid_pct, 0 := (100-valid_pct)}; }))
                `uvm_error("SEQ", "fetch crand randomize failed")
            finish_item(req);
        end
    endtask
endclass : PrefetchBuffer_fetch_crand_seq

