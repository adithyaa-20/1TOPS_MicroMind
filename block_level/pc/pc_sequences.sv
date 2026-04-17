`ifndef PC_SEQUENCES_SV
`define PC_SEQUENCES_SV

// ============================================================
// FILE    : pc_sequences.sv
// PURPOSE : All PC sequences for TC01-TC31
//           FIXED: all = changed to == inside randomize() with{}
// ============================================================

typedef enum int {
    TC01_POWER_ON_RESET        = 1,
    TC02_SEQUENTIAL_INCREMENT  = 2,
    TC03_BRANCH_TAKEN          = 3,
    TC04_JALR_JUMP             = 4,
    TC05_MRET_RETURN           = 5,
    TC06_TRAP_ENTRY            = 6,
    TC07_PC_FREEZE_HOLD        = 7,
    TC08_BUFFER_FULL_HOLD      = 8,
    TC09_FREEZE_THEN_RESUME    = 9,
    TC10_RESET_DURING_RUN      = 10,
    TC11_PC_NEXT_ADDER_SANITY  = 11,
    TC12_UNCONSTRAINED_RANDOM  = 12,
    TC13_RANDOM_FREEZE_PATTERN = 13,
    TC14_WEIGHTED_PC_SRC       = 14,
    TC15_FREEZE_DURING_JUMP    = 15,
    TC16_BURST_OF_JUMPS        = 16,
    TC17_ALTERNATING_FREEZE    = 17,
    TC18_MAX_PC_WRAP           = 18,
    TC19_TARGET_ZERO           = 19,
    TC20_TARGET_MAX            = 20,
    TC21_BOTH_FREEZE_INPUTS    = 21,
    TC22_RST_PLUS_FREEZE       = 22,
    TC23_RST_DURING_BRANCH     = 23,
    TC24_ONE_CYCLE_FREEZE      = 24,
    TC25_UNDEF_PC_SRC_101      = 25,
    TC26_UNDEF_PC_SRC_110      = 26,
    TC27_UNDEF_PC_SRC_111      = 27,
    TC28_UNALIGNED_TARGET      = 28,
    TC29_MAX_RUN               = 29,
    TC30_RAPID_FREEZE_TOGGLE   = 30,
    TC31_RESET_STORM           = 31
} pc_test_case_e;

// ============================================================
// BASE PC SEQUENCE
// ============================================================
class pc_base_seq extends riscv_base_sequence #(pc_seq_item);
    `uvm_object_utils(pc_base_seq)
    function new(string name = "pc_base_seq");
        super.new(name);
    endfunction
    virtual task body();
        `uvm_fatal("PC_SEQ","body() must be overridden")
    endtask
endclass

// ============================================================
// TC01 — Power-On Reset
// ============================================================
class pc_tc01_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc01_seq)
    function new(string name="pc_tc01_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        repeat(2) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b1;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC01","rand fail")
            finish_item(tx);
        end
        repeat(5) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC01","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC02 — Sequential PC Increment (20 cycles)
// ============================================================
class pc_tc02_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc02_seq)
    function new(string name="pc_tc02_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC02","rand fail")
        finish_item(tx);
        repeat(20) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC02","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC03 — Branch Taken
// ============================================================
class pc_tc03_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc03_seq)
    function new(string name="pc_tc03_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC03","rand fail")
        finish_item(tx);
        repeat(4) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC03","rand fail")
            finish_item(tx);
        end
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in         == 1'b0;
            pc_freeze_in   == 1'b0;
            buf_full_in    == 1'b0;
            pc_src_in      == 3'b001;
            pc_target_in   == 32'h00000100;
        }) `uvm_fatal("TC03","rand fail")
        finish_item(tx);
        repeat(2) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC03","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC04 — JALR Jump
// ============================================================
class pc_tc04_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc04_seq)
    function new(string name="pc_tc04_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC04","rand fail")
        finish_item(tx);
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b0;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
            pc_src_in   == 3'b010;
            jalr_pc_in  == 32'h000001F4;
        }) `uvm_fatal("TC04","rand fail")
        finish_item(tx);
        repeat(2) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC04","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC05 — MRET Return from Trap
// ============================================================
class pc_tc05_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc05_seq)
    function new(string name="pc_tc05_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC05","rand fail")
        finish_item(tx);
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b0;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
            pc_src_in   == 3'b011;
            mret_pc_in  == 32'h00000020;
        }) `uvm_fatal("TC05","rand fail")
        finish_item(tx);
        repeat(2) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC05","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC06 — Trap Entry
// ============================================================
class pc_tc06_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc06_seq)
    function new(string name="pc_tc06_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC06","rand fail")
        finish_item(tx);
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b0;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
            pc_src_in   == 3'b100;
            trap_pc_in  == 32'h00000200;
        }) `uvm_fatal("TC06","rand fail")
        finish_item(tx);
        repeat(2) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC06","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC07 — PC_FREEZE Hold (5 cycles)
// ============================================================
class pc_tc07_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc07_seq)
    function new(string name="pc_tc07_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC07","rand fail")
        finish_item(tx);
        repeat(8) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC07","rand fail")
            finish_item(tx);
        end
        repeat(5) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b1;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC07","rand fail")
            finish_item(tx);
        end
        repeat(3) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC07","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC08 — Buffer_full Hold (3 cycles)
// ============================================================
class pc_tc08_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc08_seq)
    function new(string name="pc_tc08_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC08","rand fail")
        finish_item(tx);
        repeat(12) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC08","rand fail")
            finish_item(tx);
        end
        repeat(3) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b1;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC08","rand fail")
            finish_item(tx);
        end
        repeat(2) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC08","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC09 — Freeze then Resume
// ============================================================
class pc_tc09_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc09_seq)
    function new(string name="pc_tc09_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC09","rand fail")
        finish_item(tx);
        repeat(16) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC09","rand fail")
            finish_item(tx);
        end
        repeat(4) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b1;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC09","rand fail")
            finish_item(tx);
        end
        repeat(5) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC09","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC10 — Reset During Run
// ============================================================
class pc_tc10_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc10_seq)
    function new(string name="pc_tc10_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC10","rand fail")
        finish_item(tx);
        repeat(20) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC10","rand fail")
            finish_item(tx);
        end
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC10","rand fail")
        finish_item(tx);
        repeat(5) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC10","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC11 — PC_NEXT Adder Sanity
// ============================================================
class pc_tc11_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc11_seq)
    function new(string name="pc_tc11_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC11","rand fail")
        finish_item(tx);
        begin
            bit [2:0] src_list [5] = '{3'b000,3'b001,3'b010,3'b011,3'b100};
            foreach(src_list[i]) begin
                repeat(2) begin
                    tx = pc_seq_item::type_id::create("tx");
                    start_item(tx);
                    if(!tx.randomize() with {
                        rst_in      == 1'b0;
                        pc_freeze_in == 1'b0;
                        buf_full_in  == 1'b0;
                        pc_src_in   == src_list[i];
                    }) `uvm_fatal("TC11","rand fail")
                    finish_item(tx);
                end
            end
        end
    endtask
endclass

// ============================================================
// TC12 — Unconstrained Random (500 transactions)
// ============================================================
class pc_tc12_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc12_seq)
    function new(string name="pc_tc12_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC12","rand fail")
        finish_item(tx);
        repeat(500) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in    dist {1'b1:=5,  1'b0:=95};
                pc_src_in dist {3'b000:=40, 3'b001:=15, 3'b010:=15,
                                3'b011:=10, 3'b100:=10,
                                [3'b101:3'b111]:=10};
            }) `uvm_fatal("TC12","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC13 — Random Freeze Pattern (200 transactions)
// ============================================================
class pc_tc13_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc13_seq)
    function new(string name="pc_tc13_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC13","rand fail")
        finish_item(tx);
        repeat(200) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in    == 1'b0;
                pc_src_in inside {[3'b000:3'b100]};
            }) `uvm_fatal("TC13","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC14 — Weighted PC_SRC Distribution (300 transactions)
// ============================================================
class pc_tc14_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc14_seq)
    function new(string name="pc_tc14_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC14","rand fail")
        finish_item(tx);
        repeat(300) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in    dist {1'b1:=2,  1'b0:=98};
                pc_src_in dist {3'b000:=60, 3'b001:=15,
                                3'b010:=10, 3'b011:=5, 3'b100:=10};
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
            }) `uvm_fatal("TC14","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC15 — Freeze During Jump (100 transactions)
// ============================================================
class pc_tc15_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc15_seq)
    function new(string name="pc_tc15_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC15","rand fail")
        finish_item(tx);
        repeat(100) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in       == 1'b0;
                pc_src_in    inside {[3'b001:3'b100]};
                (pc_freeze_in | buf_full_in) == 1'b1;
            }) `uvm_fatal("TC15","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC16 — Burst of Jumps (30 cycles)
// ============================================================
class pc_tc16_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc16_seq)
    function new(string name="pc_tc16_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        bit [2:0] src_seq[5] = '{3'b001,3'b010,3'b011,3'b100,3'b000};
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC16","rand fail")
        finish_item(tx);
        repeat(6) begin
            foreach(src_seq[i]) begin
                tx = pc_seq_item::type_id::create("tx");
                start_item(tx);
                if(!tx.randomize() with {
                    rst_in      == 1'b0;
                    pc_freeze_in == 1'b0;
                    buf_full_in  == 1'b0;
                    pc_src_in   == src_seq[i];
                }) `uvm_fatal("TC16","rand fail")
                finish_item(tx);
            end
        end
    endtask
endclass

// ============================================================
// TC17 — Alternating Freeze/Run (40 cycles)
// ============================================================
class pc_tc17_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc17_seq)
    function new(string name="pc_tc17_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC17","rand fail")
        finish_item(tx);
        for(int i=0; i<40; i++) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in       == 1'b0;
                pc_src_in    == 3'b000;
                buf_full_in  == 1'b0;
                pc_freeze_in == bit'(i % 2);
            }) `uvm_fatal("TC17","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC18 — Max PC Wrap
// ============================================================
class pc_tc18_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc18_seq)
    function new(string name="pc_tc18_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC18","rand fail")
        finish_item(tx);
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b0;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
            pc_src_in   == 3'b010;
            jalr_pc_in  == 32'hFFFFFFFC;
        }) `uvm_fatal("TC18","rand fail")
        finish_item(tx);
        repeat(3) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC18","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC19 — Branch Target = 0x0
// ============================================================
class pc_tc19_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc19_seq)
    function new(string name="pc_tc19_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC19","rand fail")
        finish_item(tx);
        repeat(5) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC19","rand fail")
            finish_item(tx);
        end
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in        == 1'b0;
            pc_freeze_in  == 1'b0;
            buf_full_in   == 1'b0;
            pc_src_in     == 3'b001;
            pc_target_in  == 32'h00000000;
        }) `uvm_fatal("TC19","rand fail")
        finish_item(tx);
        repeat(3) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC19","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC20 — Target = 0xFFFFFFFC
// ============================================================
class pc_tc20_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc20_seq)
    function new(string name="pc_tc20_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC20","rand fail")
        finish_item(tx);
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b0;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
            pc_src_in   == 3'b010;
            jalr_pc_in  == 32'hFFFFFFFC;
        }) `uvm_fatal("TC20","rand fail")
        finish_item(tx);
        repeat(3) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC20","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC21 — Both Freeze Inputs Simultaneously
// ============================================================
class pc_tc21_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc21_seq)
    function new(string name="pc_tc21_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC21","rand fail")
        finish_item(tx);
        repeat(5) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC21","rand fail")
            finish_item(tx);
        end
        repeat(3) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b1;
                buf_full_in  == 1'b1;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC21","rand fail")
            finish_item(tx);
        end
        repeat(2) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC21","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC22 — RST + FREEZE Simultaneously
// ============================================================
class pc_tc22_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc22_seq)
    function new(string name="pc_tc22_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC22","rand fail")
        finish_item(tx);
        repeat(8) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC22","rand fail")
            finish_item(tx);
        end
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_freeze_in == 1'b1;
            buf_full_in  == 1'b0;
            pc_src_in   == 3'b000;
        }) `uvm_fatal("TC22","rand fail")
        finish_item(tx);
        repeat(3) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC22","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC23 — RST During Branch
// ============================================================
class pc_tc23_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc23_seq)
    function new(string name="pc_tc23_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC23","rand fail")
        finish_item(tx);
        repeat(5) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC23","rand fail")
            finish_item(tx);
        end
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in       == 1'b1;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
            pc_src_in    == 3'b001;
            pc_target_in == 32'hDEAD0004;
        }) `uvm_fatal("TC23","rand fail")
        finish_item(tx);
        repeat(3) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC23","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC24 — One-Cycle Freeze
// ============================================================
class pc_tc24_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc24_seq)
    function new(string name="pc_tc24_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC24","rand fail")
        finish_item(tx);
        repeat(5) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC24","rand fail")
            finish_item(tx);
        end
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b0;
            pc_freeze_in == 1'b1;
            buf_full_in  == 1'b0;
            pc_src_in   == 3'b000;
        }) `uvm_fatal("TC24","rand fail")
        finish_item(tx);
        repeat(4) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC24","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC25 — Undefined PC_SRC = 3'b101
// ============================================================
class pc_tc25_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc25_seq)
    function new(string name="pc_tc25_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC25","rand fail")
        finish_item(tx);
        repeat(5) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            tx.valid_pc_src_c.constraint_mode(0);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b101;
            }) `uvm_fatal("TC25","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC26 — Undefined PC_SRC = 3'b110
// ============================================================
class pc_tc26_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc26_seq)
    function new(string name="pc_tc26_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC26","rand fail")
        finish_item(tx);
        repeat(5) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            tx.valid_pc_src_c.constraint_mode(0);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b110;
            }) `uvm_fatal("TC26","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC27 — Undefined PC_SRC = 3'b111
// ============================================================
class pc_tc27_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc27_seq)
    function new(string name="pc_tc27_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC27","rand fail")
        finish_item(tx);
        repeat(5) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            tx.valid_pc_src_c.constraint_mode(0);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b111;
            }) `uvm_fatal("TC27","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC28 — Unaligned PC_TARGET
// ============================================================
class pc_tc28_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc28_seq)
    function new(string name="pc_tc28_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC28","rand fail")
        finish_item(tx);
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        tx.word_align_c.constraint_mode(0);
        if(!tx.randomize() with {
            rst_in       == 1'b0;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
            pc_src_in    == 3'b001;
            pc_target_in == 32'h00000003;
        }) `uvm_fatal("TC28","rand fail")
        finish_item(tx);
        repeat(3) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b0;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
                pc_src_in   == 3'b000;
            }) `uvm_fatal("TC28","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC29 — Maximum Run (50000 transactions)
// ============================================================
class pc_tc29_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc29_seq)
    function new(string name="pc_tc29_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC29","rand fail")
        finish_item(tx);
        repeat(50000) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in    dist {1'b1:=2,  1'b0:=98};
                pc_src_in inside {[3'b000:3'b100]};
            }) `uvm_fatal("TC29","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC30 — Rapid Freeze Toggling (200 cycles)
// ============================================================
class pc_tc30_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc30_seq)
    function new(string name="pc_tc30_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        bit [2:0] src_cycle[5] = '{3'b000,3'b001,3'b010,3'b011,3'b100};
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC30","rand fail")
        finish_item(tx);
        for(int i=0; i<200; i++) begin
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in       == 1'b0;
                buf_full_in  == 1'b0;
                pc_freeze_in == bit'(i % 2);
                pc_src_in    == src_cycle[i % 5];
            }) `uvm_fatal("TC30","rand fail")
            finish_item(tx);
        end
    endtask
endclass

// ============================================================
// TC31 — Reset Storm (100 resets every 10 cycles)
// ============================================================
class pc_tc31_seq extends pc_base_seq;
    `uvm_object_utils(pc_tc31_seq)
    function new(string name="pc_tc31_seq"); super.new(name); endfunction
    task body();
        pc_seq_item tx;
        tx = pc_seq_item::type_id::create("tx");
        start_item(tx);
        if(!tx.randomize() with {
            rst_in      == 1'b1;
            pc_src_in   == 3'b000;
            pc_freeze_in == 1'b0;
            buf_full_in  == 1'b0;
        }) `uvm_fatal("TC31","rand fail")
        finish_item(tx);
        repeat(100) begin
            repeat(9) begin
                tx = pc_seq_item::type_id::create("tx");
                start_item(tx);
                if(!tx.randomize() with {
                    rst_in      == 1'b0;
                    pc_freeze_in == 1'b0;
                    buf_full_in  == 1'b0;
                    pc_src_in   inside {[3'b000:3'b100]};
                }) `uvm_fatal("TC31","rand fail")
                finish_item(tx);
            end
            tx = pc_seq_item::type_id::create("tx");
            start_item(tx);
            if(!tx.randomize() with {
                rst_in      == 1'b1;
                pc_src_in   == 3'b000;
                pc_freeze_in == 1'b0;
                buf_full_in  == 1'b0;
            }) `uvm_fatal("TC31","rand fail")
            finish_item(tx);
        end
    endtask
endclass

`endif
