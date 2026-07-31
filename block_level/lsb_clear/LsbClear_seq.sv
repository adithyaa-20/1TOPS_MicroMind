`ifndef LSBCLEAR_SEQ_SV
`define LSBCLEAR_SEQ_SV

// ─── Base sequence ────────────────────────────────────────────────────────────
class LsbClear_base_seq #(parameter WIDTH = 32) extends uvm_sequence #(LsbClear_seq_item #(WIDTH));
    `uvm_object_param_utils(LsbClear_base_seq #(WIDTH))
    function new(string name = "LsbClear_base_seq");
        super.new(name);
    endfunction
endclass

// ─── Random sequence — full unconstrained random (alu_op biased via seq_item dist) ─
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

// ─── Directed: all four LSB[1:0] patterns, WITH JALR opcode ───────────────────
class LsbClear_directed_lsb_seq #(parameter WIDTH = 32) extends LsbClear_base_seq #(WIDTH);
    `uvm_object_param_utils(LsbClear_directed_lsb_seq #(WIDTH))

    function new(string name = "LsbClear_directed_lsb_seq");
        super.new(name);
    endfunction

    task body();
        LsbClear_seq_item #(WIDTH) item;
        logic [1:0] lsb_patterns [4] = '{2'b00, 2'b01, 2'b10, 2'b11};

        foreach (lsb_patterns[i]) begin
            repeat (20) begin
                item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
                start_item(item);
                if (!item.randomize() with {
                        alu_result[1:0] == lsb_patterns[i];
                        alu_op == `ALU_JALR;
                    })
                    `uvm_fatal("RAND_FAIL", "LsbClear_directed_lsb_seq: randomize failed")
                finish_item(item);
            end
        end
    endtask
endclass

// ─── Directed: all four LSB[1:0] patterns, WITHOUT JALR opcode ────────────────
// Verifies misalign never asserts when the op isn't JALR, even if unaligned.
class LsbClear_non_jalr_seq #(parameter WIDTH = 32) extends LsbClear_base_seq #(WIDTH);
    `uvm_object_param_utils(LsbClear_non_jalr_seq #(WIDTH))

    function new(string name = "LsbClear_non_jalr_seq");
        super.new(name);
    endfunction

    task body();
        LsbClear_seq_item #(WIDTH) item;
        logic [1:0] lsb_patterns [4] = '{2'b00, 2'b01, 2'b10, 2'b11};

        foreach (lsb_patterns[i]) begin
            repeat (10) begin
                item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
                start_item(item);
                if (!item.randomize() with {
                        alu_result[1:0] == lsb_patterns[i];
                        alu_op != `ALU_JALR;
                    })
                    `uvm_fatal("RAND_FAIL", "LsbClear_non_jalr_seq: randomize failed")
                finish_item(item);
            end
        end
    endtask
endclass

// ─── Directed: toggle — walking-1 and walking-0 across all bits (JALR op) ─────
class LsbClear_toggle_seq #(parameter WIDTH = 32) extends LsbClear_base_seq #(WIDTH);
    `uvm_object_param_utils(LsbClear_toggle_seq #(WIDTH))

    function new(string name = "LsbClear_toggle_seq");
        super.new(name);
    endfunction

    task body();
        LsbClear_seq_item #(WIDTH) item;

        // Walking-1: each bit goes 0→1
        for (int b = 0; b < WIDTH; b++) begin
            item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
            start_item(item);
            item.alu_result = '0;
            item.alu_op     = `ALU_JALR;
            finish_item(item);

            item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
            start_item(item);
            item.alu_result = ({{(WIDTH-1){1'b0}}, 1'b1} << b);
            item.alu_op     = `ALU_JALR;
            finish_item(item);
        end

        // Walking-0: each bit goes 1→0
        for (int b = 0; b < WIDTH; b++) begin
            item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
            start_item(item);
            item.alu_result = '1;
            item.alu_op     = `ALU_JALR;
            finish_item(item);

            item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
            start_item(item);
            item.alu_result = ~({{(WIDTH-1){1'b0}}, 1'b1} << b);
            item.alu_op     = `ALU_JALR;
            finish_item(item);
        end
    endtask
endclass

// ─── Directed: corner cases (JALR op) ─────────────────────────────────────────
class LsbClear_corner_seq #(parameter WIDTH = 32) extends LsbClear_base_seq #(WIDTH);
    `uvm_object_param_utils(LsbClear_corner_seq #(WIDTH))

    function new(string name = "LsbClear_corner_seq");
        super.new(name);
    endfunction

    task body();
        LsbClear_seq_item #(WIDTH) item;

        item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
        start_item(item);
        item.alu_result = '0;
        item.alu_op     = `ALU_JALR;
        finish_item(item);

        item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
        start_item(item);
        item.alu_result = '1;
        item.alu_op     = `ALU_JALR;
        finish_item(item);

        item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
        start_item(item);
        item.alu_result = {(WIDTH/2){2'b01}};
        item.alu_op     = `ALU_JALR;
        finish_item(item);

        item = LsbClear_seq_item #(WIDTH)::type_id::create("item");
        start_item(item);
        item.alu_result = {(WIDTH/2){2'b10}};
        item.alu_op     = `ALU_JALR;
        finish_item(item);
    endtask
endclass

`endif
