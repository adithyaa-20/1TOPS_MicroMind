`ifndef PC_SEQ_SV
`define PC_SEQ_SV

// Base sequence
class Pc_base_seq extends uvm_sequence #(Pc_seq_item);
    `uvm_object_utils(Pc_base_seq)
    function new(string name = "Pc_base_seq");
        super.new(name);
    endfunction
endclass

// Reset sequence - explicitly asserts and deasserts reset
class Pc_reset_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_reset_seq)
    function new(string name = "Pc_reset_seq");
        super.new(name);
    endfunction

    task body();
        Pc_seq_item req;
        repeat (3) begin
            req = Pc_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                rst_n       == 1'b0;
                pc_freeze   == 1'b0;
                buffer_full == 1'b0;
            });
            finish_item(req);
        end
        req = Pc_seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with { rst_n == 1'b1; pc_src == `PC_NEXT_IN; });
        finish_item(req);
    endtask
endclass

// Directed sequence: drive every pc_src value once, no freeze
class Pc_all_src_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_all_src_seq)
    function new(string name = "Pc_all_src_seq");
        super.new(name);
    endfunction

    task body();
        bit [`PC_SRC_WIDTH-1:0] srcs[5] = '{`PC_NEXT_IN, `PC_TARGET, `JALR_PC, `MRET_PC, `TRAP_PC};
        Pc_seq_item req;
        foreach (srcs[i]) begin
            req = Pc_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                rst_n       == 1'b1;
                pc_src      == srcs[i];
                pc_freeze   == 1'b0;
                buffer_full == 1'b0;
            });
            finish_item(req);
        end
    endtask
endclass

// Directed sequence: pc_freeze asserted, pc_current must hold
class Pc_freeze_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_freeze_seq)
    function new(string name = "Pc_freeze_seq");
        super.new(name);
    endfunction

    task body();
        Pc_seq_item req;
        repeat (5) begin
            req = Pc_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                rst_n       == 1'b1;
                pc_freeze   == 1'b1;
                buffer_full == 1'b0;
            });
            finish_item(req);
        end
    endtask
endclass

// Directed sequence: buffer_full asserted, pc_current must hold
class Pc_buffer_full_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_buffer_full_seq)
    function new(string name = "Pc_buffer_full_seq");
        super.new(name);
    endfunction

    task body();
        Pc_seq_item req;
        repeat (5) begin
            req = Pc_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with {
                rst_n       == 1'b1;
                pc_freeze   == 1'b0;
                buffer_full == 1'b1;
            });
            finish_item(req);
        end
    endtask
endclass

// Directed sequence: illegal / default pc_src encoding (e.g. 3'd5, 3'd6, 3'd7)
class Pc_illegal_src_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_illegal_src_seq)
    function new(string name = "Pc_illegal_src_seq");
        super.new(name);
    endfunction

    task body();
        bit [`PC_SRC_WIDTH-1:0] illegal[3] = '{3'd5, 3'd6, 3'd7};
        Pc_seq_item req;
        foreach (illegal[i]) begin
            req = Pc_seq_item::type_id::create("req");
            req.c_pc_src_legal.constraint_mode(0); // allow out-of-range pc_src past c_pc_src_legal
            start_item(req);
            assert(req.randomize() with {
                rst_n       == 1'b1;
                pc_src      == illegal[i];
                pc_freeze   == 1'b0;
                buffer_full == 1'b0;
            });
            finish_item(req);
        end
    endtask
endclass

// Fully random sequence for closing remaining coverage
class Pc_random_seq extends Pc_base_seq;
    `uvm_object_utils(Pc_random_seq)

    rand int unsigned num_items;
    constraint c_num_items { num_items inside {[50:100]}; }

    function new(string name = "Pc_random_seq");
        super.new(name);
    endfunction

    task body();
        Pc_seq_item req;
        repeat (num_items) begin
            req = Pc_seq_item::type_id::create("req");
            start_item(req);
            assert(req.randomize() with { rst_n == 1'b1; });
            finish_item(req);
        end
    endtask
endclass

`endif
