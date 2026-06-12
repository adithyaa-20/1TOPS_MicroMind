`ifndef LSBCLEAR_SEQ_SV
`define LSBCLEAR_SEQ_SV

// ─── Base sequence ────────────────────────────────────────────────────────────
class LsbClear_base_seq #(parameter WIDTH = 32) extends uvm_sequence #(LsbClear_seq_item #(WIDTH));
    `uvm_object_param_utils(LsbClear_base_seq #(WIDTH))
    function new(string name = "LsbClear_base_seq");
        super.new(name);
    endfunction
endclass

// ─── Random sequence — full unconstrained random ──────────────────────────────
class LsbClear_rand_seq #(parameter WIDTH = 32) extends LsbClear_base_seq #(WIDTH);
    `uvm_object_param_utils(LsbClear_rand_seq #(WIDTH))

    int unsigned num_txns = 500;

    function new(string name = "LsbClear_rand_seq");
        super.new(name);
    endfunction

    task body();
        LsbClear_seq_item #(WIDTH) item;
        repeat (num_txns) begin
            item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
            start_item(item);
            if (!item.randomize())
                `uvm_fatal("RAND_FAIL", "LsbClear_rand_seq: randomize failed")
            finish_item(item);
        end
    endtask
endclass

// ─── Directed: all four LSB[1:0] patterns ─────────────────────────────────────
class LsbClear_directed_lsb_seq #(parameter WIDTH = 32) extends LsbClear_base_seq #(WIDTH);
    `uvm_object_param_utils(LsbClear_directed_lsb_seq #(WIDTH))

    function new(string name = "LsbClear_directed_lsb_seq");
        super.new(name);
    endfunction

    task body();
        LsbClear_seq_item #(WIDTH) item;
        logic [1:0] lsb_patterns [4] = '{2'b00, 2'b01, 2'b10, 2'b11};

        // Drive each pattern multiple times with varying upper bits
        foreach (lsb_patterns[i]) begin
            repeat (20) begin
                item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
                start_item(item);
                if (!item.randomize() with { alu_result[1:0] == lsb_patterns[i]; })
                    `uvm_fatal("RAND_FAIL", "LsbClear_directed_lsb_seq: randomize failed")
                finish_item(item);
            end
        end
    endtask
endclass

// ─── Directed: toggle — walking-1 and walking-0 across all bits ───────────────
class LsbClear_toggle_seq #(parameter WIDTH = 32) extends LsbClear_base_seq #(WIDTH);
    `uvm_object_param_utils(LsbClear_toggle_seq #(WIDTH))

    function new(string name = "LsbClear_toggle_seq");
        super.new(name);
    endfunction

    task body();
        LsbClear_seq_item #(WIDTH) item;

        // Walking-1: each bit goes 0→1
        for (int b = 0; b < WIDTH; b++) begin
            // drive 0 first
            item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
            start_item(item);
            item.alu_result = '0;
            finish_item(item);
            // then drive 1 on bit b
            item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
            start_item(item);
            item.alu_result = ({{(WIDTH-1){1'b0}}, 1'b1} << b);
            finish_item(item);
        end

        // Walking-0: each bit goes 1→0
        for (int b = 0; b < WIDTH; b++) begin
            // drive all-ones first
            item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
            start_item(item);
            item.alu_result = '1;
            finish_item(item);
            // then clear bit b
            item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
            start_item(item);
            item.alu_result = ~({{(WIDTH-1){1'b0}}, 1'b1} << b);
            finish_item(item);
        end
    endtask
endclass

// ─── Directed: corner cases ───────────────────────────────────────────────────
class LsbClear_corner_seq #(parameter WIDTH = 32) extends LsbClear_base_seq #(WIDTH);
    `uvm_object_param_utils(LsbClear_corner_seq #(WIDTH))

    function new(string name = "LsbClear_corner_seq");
        super.new(name);
    endfunction

    task body();
        LsbClear_seq_item #(WIDTH) item;

        // All-zeros
        item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
        start_item(item);
        item.alu_result = '0;
        finish_item(item);

        // All-ones
        item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
        start_item(item);
        item.alu_result = '1;
        finish_item(item);

        // Alternating 0101...
        item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
        start_item(item);
        item.alu_result = {(WIDTH/2){2'b01}};
        finish_item(item);

        // Alternating 1010...
        item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
        start_item(item);
        item.alu_result = {(WIDTH/2){2'b10}};
        finish_item(item);
    endtask
endclass

`endif
