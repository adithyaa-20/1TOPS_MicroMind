`ifndef MULDIVUNIT_SEQ_SV
`define MULDIVUNIT_SEQ_SV

// ================================================================
// Directed base
// ================================================================
class MulDivUnit_directed_base_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_directed_base_seq)
    function new(string name = "MulDivUnit_directed_base_seq");
        super.new(name);
    endfunction
    task body(); endtask
    task send(logic [5:0] ctrl, logic [31:0] a, logic [31:0] b);
        MulDivUnit_seq_item item;
        item = MulDivUnit_seq_item::type_id::create("item");
        start_item(item);
        item.constraint_mode(0);
        if (!item.randomize() with {
            alu_ctrl == ctrl;
            rd_1     == a;
            rd_2     == b;
            rst_n    == 1'b1;    // no reset during normal ops
        }) `uvm_fatal("SEQ", "Directed randomization failed")
        finish_item(item);
    endtask
endclass


// ================================================================
// UPDATED — was: hits C_req_while_busy by holding alu_ctrl valid
// just long enough to sample md_req and md_busy high together.
// That cover point is now unreachable by construction: op_issued
// is latched the same edge md_busy first goes high, so md_req
// (gated by !op_issued) can never be sampled true while md_busy is
// true.
//
// Repurposed as the actual regression test for the op_issued fix:
// hold alu_ctrl/rd_1/rd_2 valid across the ENTIRE busy window (the
// driver's hold_req now waits out md_busy plus one extra cycle,
// instead of a fixed 2 cycles). This recreates "instruction still
// parked in EX" for both a normal 33-cycle op and a 1-cycle
// shortcut op, hitting the exact instant (the shortcut_pending
// release / busy-fall edge) the old RTL used md_busy — instead of
// op_issued — as the reload gate and silently restarted the op.
// A10 in the assertion module checks this directly; this sequence
// just has to keep alu_ctrl held long enough to give it a chance
// to fire.
// ================================================================
class MulDivUnit_req_while_busy_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_req_while_busy_seq)
    function new(string name = "MulDivUnit_req_while_busy_seq");
        super.new(name);
    endfunction
    task send_hold(logic [5:0] ctrl, logic [31:0] a, logic [31:0] b);
        MulDivUnit_seq_item item;
        item = MulDivUnit_seq_item::type_id::create("item");
        start_item(item);
        item.constraint_mode(0);
        if (!item.randomize() with {
            alu_ctrl == ctrl;
            rd_1     == a;
            rd_2     == b;
            rst_n    == 1'b1;
        }) `uvm_fatal("SEQ", "Directed randomization failed")
        item.hold_req = 1'b1;
        finish_item(item);
    endtask
    task body();
        // Normal (33-cycle) ops held across their full duration
        send_hold(`ALU_MUL, 32'h1234_5678, 32'h8765_4321);
        send_hold(`ALU_DIV, 32'hDEAD_BEEF, 32'h0000_0007);
        // Shortcut (1-cycle) ops held across their (short) duration —
        // the completion dip happens on the very next cycle here, so
        // this is the tightest version of the bug window.
        send_hold(`ALU_MUL,  32'h0000_0000, 32'hDEAD_BEEF); // zero-operand shortcut
        send_hold(`ALU_DIV,  32'h1234_5678, 32'h0000_0000); // div-by-zero shortcut
    endtask
endclass


// ================================================================
// NEW — widened hold_req coverage: every opcode, normal + a
// representative shortcut branch each. This is what actually drives
// A13 (op_issued "hold" branch) and the branch-coverage gap left by
// only exercising MUL/DIV in MulDivUnit_req_while_busy_seq.
// ================================================================
class MulDivUnit_op_issued_full_coverage_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_op_issued_full_coverage_seq)
    function new(string name = "MulDivUnit_op_issued_full_coverage_seq");
        super.new(name);
    endfunction

    task send_hold(logic [5:0] ctrl, logic [31:0] a, logic [31:0] b);
        MulDivUnit_seq_item item;
        item = MulDivUnit_seq_item::type_id::create("item");
        start_item(item);
        item.constraint_mode(0);
        if (!item.randomize() with {
            alu_ctrl == ctrl;
            rd_1     == a;
            rd_2     == b;
            rst_n    == 1'b1;
        }) `uvm_fatal("SEQ", "Directed randomization failed")
        item.hold_req = 1'b1;
        finish_item(item);
    endtask

    task body();
        // ---- Normal (33-cycle) op held, one per opcode ----
        send_hold(`ALU_MUL,   32'h1234_5678, 32'h0000_0007);
        send_hold(`ALU_MULH,  32'h1234_5678, 32'h0000_1234);
        send_hold(`ALU_MULSU, 32'h1234_5678, 32'h0000_0064);
        send_hold(`ALU_MULU,  32'h1234_5678, 32'h9ABC_DEF0);
        send_hold(`ALU_DIV,   32'd1000,       32'd7);
        send_hold(`ALU_DIVU,  32'd1000,       32'd7);
        send_hold(`ALU_REM,   32'd1000,       32'd7);
        send_hold(`ALU_REMU,  32'd1000,       32'd7);

        // ---- Shortcut (1-cycle) op held, per opcode, per branch ----
        // MUL
        send_hold(`ALU_MUL,   32'h0000_0000, 32'hDEAD_BEEF); // zero operand
        send_hold(`ALU_MUL,   32'hDEAD_BEEF, 32'h0000_0001); // identity rd_2==1
        send_hold(`ALU_MUL,   32'h0000_0001, 32'hDEAD_BEEF); // identity rd_1==1
        send_hold(`ALU_MUL,   32'hDEAD_BEEF, 32'hFFFF_FFFF); // negation rd_2==-1
        send_hold(`ALU_MUL,   32'hFFFF_FFFF, 32'hDEAD_BEEF); // negation rd_1==-1
        // MULH
        send_hold(`ALU_MULH,  32'h0000_0000, 32'hDEAD_BEEF); // zero operand
        send_hold(`ALU_MULH,  32'hDEAD_BEEF, 32'hFFFF_FFFF); // rd_2==-1
        send_hold(`ALU_MULH,  32'hFFFF_FFFF, 32'hDEAD_BEEF); // rd_1==-1
        send_hold(`ALU_MULH,  32'h0000_0001, 32'h7FFF_FFFF); // rd_1==1
        send_hold(`ALU_MULH,  32'h7FFF_FFFF, 32'h0000_0001); // rd_2==1
        // MULU
        send_hold(`ALU_MULU,  32'h0000_0000, 32'hDEAD_BEEF); // zero operand
        send_hold(`ALU_MULU,  32'h0000_0001, 32'hDEAD_BEEF); // rd_1==1
        send_hold(`ALU_MULU,  32'hDEAD_BEEF, 32'h0000_0001); // rd_2==1
        // MULSU
        send_hold(`ALU_MULSU, 32'h0000_0000, 32'hDEAD_BEEF); // zero operand
        send_hold(`ALU_MULSU, 32'hDEAD_BEEF, 32'h0000_0001); // rd_2==1, rd_1 negative
        send_hold(`ALU_MULSU, 32'h7FFF_FFFF, 32'h0000_0001); // rd_2==1, rd_1 positive
        send_hold(`ALU_MULSU, 32'h0000_0001, 32'hDEAD_BEEF); // rd_1==1
        // DIV
        send_hold(`ALU_DIV,   32'hABCD_1234, 32'h0000_0000); // div-by-zero
        send_hold(`ALU_DIV,   32'h8000_0000, 32'hFFFF_FFFF); // INT_MIN/-1
        send_hold(`ALU_DIV,   32'h0000_0000, 32'h0000_0005); // zero dividend
        send_hold(`ALU_DIV,   32'h0000_0064, 32'h0000_0001); // divisor==1
        send_hold(`ALU_DIV,   32'h0000_0064, 32'h0000_0064); // equal operands
        send_hold(`ALU_DIV,   32'h0000_0003, 32'hFFFF_FFFB); // |rd1|<|rd2|
        // DIVU
        send_hold(`ALU_DIVU,  32'hABCD_1234, 32'h0000_0000); // div-by-zero
        send_hold(`ALU_DIVU,  32'h0000_0000, 32'h0000_0005); // zero dividend
        send_hold(`ALU_DIVU,  32'h0000_0064, 32'h0000_0001); // divisor==1
        send_hold(`ALU_DIVU,  32'h0000_0064, 32'h0000_0064); // equal operands
        send_hold(`ALU_DIVU,  32'h0000_0003, 32'h0000_00FF); // rd1<rd2
        // REM
        send_hold(`ALU_REM,   32'hABCD_1234, 32'h0000_0000); // div-by-zero
        send_hold(`ALU_REM,   32'h8000_0000, 32'hFFFF_FFFF); // INT_MIN/-1
        send_hold(`ALU_REM,   32'h0000_0000, 32'h0000_0005); // zero dividend
        send_hold(`ALU_REM,   32'h0000_0064, 32'h0000_0001); // divisor==1
        send_hold(`ALU_REM,   32'h0000_0064, 32'h0000_0064); // equal operands
        send_hold(`ALU_REM,   32'h0000_0003, 32'hFFFF_FFFB); // |rd1|<|rd2|
        // REMU
        send_hold(`ALU_REMU,  32'hABCD_1234, 32'h0000_0000); // div-by-zero
        send_hold(`ALU_REMU,  32'h0000_0000, 32'h0000_0005); // zero dividend
        send_hold(`ALU_REMU,  32'h0000_0064, 32'h0000_0001); // divisor==1
        send_hold(`ALU_REMU,  32'h0000_0064, 32'h0000_0064); // equal operands
        send_hold(`ALU_REMU,  32'h0000_0003, 32'h0000_00FF); // rd1<rd2
    endtask
endclass


// ================================================================
// Reset sequence — asserts rst_n=0 for one cycle
// ================================================================
class MulDivUnit_reset_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_reset_seq)
    function new(string name = "MulDivUnit_reset_seq");
        super.new(name);
    endfunction
    task body();
        MulDivUnit_seq_item item;
        item = MulDivUnit_seq_item::type_id::create("rst_item");
        start_item(item);
        item.constraint_mode(0);
        if (!item.randomize() with {
            rst_n    == 1'b0;    // assert active-LOW reset
            alu_ctrl == `ALU_MUL;
            rd_1     == 32'h0;
            rd_2     == 32'h0;
        }) `uvm_fatal("SEQ", "Reset randomization failed")
        finish_item(item);
    endtask
endclass


// ================================================================
// TC01: Sanity
// ================================================================
class MulDivUnit_sanity_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_sanity_seq)
    function new(string name = "MulDivUnit_sanity_seq");
        super.new(name);
    endfunction
    task body();
        send(`ALU_MUL, 32'd5, 32'd3);
    endtask
endclass


// ================================================================
// TC02-TC18: Directed
// ================================================================
class MulDivUnit_directed_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_directed_seq)
    function new(string name = "MulDivUnit_directed_seq");
        super.new(name);
    endfunction
    task body();
        send(`ALU_MUL,   32'd100,         32'd200);
        send(`ALU_MUL,   32'hFFFF_FF9C,   32'hFFFF_FF38);
        send(`ALU_MUL,   32'hFFFF_FFCE,   32'd4);
        send(`ALU_MULH,  32'h7FFF_FFFF,   32'h7FFF_FFFF);
        send(`ALU_MULSU, 32'h8000_0000,   32'hFFFF_FFFF);
        send(`ALU_MULU,  32'hFFFF_FFFF,   32'hFFFF_FFFF);
        send(`ALU_DIV,   32'd100,          32'd7);
        send(`ALU_DIV,   32'hFFFF_FF9C,    32'd7);
        send(`ALU_DIVU,  32'hFFFF_FFFF,    32'd3);
        send(`ALU_REM,   32'hFFFF_FF9C,    32'd7);
        send(`ALU_REMU,  32'hFFFF_FFFF,    32'd10);
        send(`ALU_DIV,   32'd42,            32'h0);
        send(`ALU_DIVU,  32'd42,            32'h0);
        send(`ALU_REM,   32'd42,            32'h0);
        send(`ALU_REMU,  32'd42,            32'h0);
        send(`ALU_DIV,   32'h8000_0000,     32'hFFFF_FFFF);
        send(`ALU_REM,   32'h8000_0000,     32'hFFFF_FFFF);
    endtask
endclass


// ================================================================
// TC19-TC20: Reset mid-operation
// ================================================================
class MulDivUnit_reset_mid_op_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_reset_mid_op_seq)
    function new(string name = "MulDivUnit_reset_mid_op_seq");
        super.new(name);
    endfunction
    task body();
        MulDivUnit_seq_item rst_item;
        send(`ALU_MUL, 32'hDEAD_BEEF, 32'hCAFE_BABE);
        rst_item = MulDivUnit_seq_item::type_id::create("rst_item");
        start_item(rst_item);
        rst_item.constraint_mode(0);
        if (!rst_item.randomize() with {
            rst_n == 1'b0; alu_ctrl == `ALU_MUL;
            rd_1 == 32'h0; rd_2 == 32'h0;
        }) `uvm_fatal("SEQ", "rst_item randomize failed")
        finish_item(rst_item);

        send(`ALU_DIV, 32'hDEAD_BEEF, 32'hCAFE_BABE);
        start_item(rst_item);
        rst_item.constraint_mode(0);
        if (!rst_item.randomize() with {
            rst_n == 1'b0; alu_ctrl == `ALU_DIV;
            rd_1 == 32'h0; rd_2 == 32'h0;
        }) `uvm_fatal("SEQ", "rst_item randomize failed")
        finish_item(rst_item);
    endtask
endclass


// ================================================================
// TC21: Back-to-back blocking
// ================================================================
class MulDivUnit_backtoback_block_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_backtoback_block_seq)
    function new(string name = "MulDivUnit_backtoback_block_seq");
        super.new(name);
    endfunction
    task body();
        send(`ALU_MUL, 32'd1000, 32'd2000);
        send(`ALU_DIV, 32'd999,  32'd3);
    endtask
endclass


// ================================================================
// TC22: Pure random
// ================================================================
class MulDivUnit_pure_rand_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_pure_rand_seq)
    int unsigned n_txns = 200;
    function new(string name = "MulDivUnit_pure_rand_seq");
        super.new(name);
    endfunction
    task body();
        MulDivUnit_seq_item item;
        repeat (n_txns) begin
            item = MulDivUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with { rst_n == 1'b1; })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass


// ================================================================
// TC23: Constrained random
// ================================================================
class MulDivUnit_rand_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_rand_seq)
    int unsigned n_txns = 400;
    function new(string name = "MulDivUnit_rand_seq");
        super.new(name);
    endfunction
    task body();
        MulDivUnit_seq_item item;
        repeat (n_txns) begin
            item = MulDivUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with { rst_n == 1'b1; })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass


// ================================================================
// TC24: Divide-heavy
// ================================================================
class MulDivUnit_div_heavy_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_div_heavy_seq)
    int unsigned n_txns = 200;
    function new(string name = "MulDivUnit_div_heavy_seq");
        super.new(name);
    endfunction
    task body();
        MulDivUnit_seq_item item;
        repeat (n_txns) begin
            item = MulDivUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                rst_n == 1'b1;
                alu_ctrl inside {`ALU_DIV, `ALU_DIVU, `ALU_REM, `ALU_REMU};
                rd_2 dist { 32'h0 :/ 20, [32'h1:32'hFFFF_FFFF] :/ 80 };
            }) `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass


// ================================================================
// TC25: Multiply-heavy extreme
// ================================================================
class MulDivUnit_mul_extreme_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_mul_extreme_seq)
    int unsigned n_txns = 200;
    function new(string name = "MulDivUnit_mul_extreme_seq");
        super.new(name);
    endfunction
    task body();
        MulDivUnit_seq_item item;
        repeat (n_txns) begin
            item = MulDivUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                rst_n == 1'b1;
                alu_ctrl inside {`ALU_MUL, `ALU_MULH, `ALU_MULSU, `ALU_MULU};
                rd_1 dist {
                    32'h7FFF_FFFF :/ 15, 32'h8000_0000 :/ 15,
                    [32'h0:32'hFFFF_FFFF] :/ 70
                };
                rd_2 dist {
                    32'h7FFF_FFFF :/ 15, 32'h8000_0000 :/ 15,
                    [32'h0:32'hFFFF_FFFF] :/ 70
                };
            }) `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass


// ================================================================
// TC26-TC32: Corner cases
// ================================================================
class MulDivUnit_corner_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_corner_seq)
    function new(string name = "MulDivUnit_corner_seq");
        super.new(name);
    endfunction
    task body();
        send(`ALU_MUL,   32'h0,          32'hDEAD_BEEF);
        send(`ALU_MUL,   32'h8000_0000,  32'hFFFF_FFFF);
        send(`ALU_DIV,   32'd12345,       32'd12345);
        send(`ALU_DIV,   32'h8000_0000,  32'h1);
        send(`ALU_DIVU,  32'hFFFF_FFFF,  32'hFFFF_FFFF);
        send(`ALU_REM,   32'd100,         32'd10);
        send(`ALU_MULU,  32'hFFFF_FFFF,  32'hFFFF_FFFF);
    endtask
endclass


// ================================================================
// TC33-TC35: Error/illegal
// ================================================================
class MulDivUnit_error_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_error_seq)
    function new(string name = "MulDivUnit_error_seq");
        super.new(name);
    endfunction
    task body();
        MulDivUnit_seq_item rst_item;
        send(`ALU_ADD,  32'hAAAA_AAAA, 32'h5555_5555);
        send(`ALU_MUL,  32'h1234_5678, 32'h8765_4321);
        send(`ALU_DIV,  32'h1234_5678, 32'h8765_4321);
        rst_item = MulDivUnit_seq_item::type_id::create("rst_item");
        start_item(rst_item);
        rst_item.constraint_mode(0);
        if (!rst_item.randomize() with {
            rst_n == 1'b0; alu_ctrl == 6'h0;
            rd_1 == 32'h0; rd_2 == 32'h0;
        }) `uvm_fatal("SEQ", "rst_item randomize failed")
        finish_item(rst_item);
    endtask
endclass


// ================================================================
// Multiply corner cases
// ================================================================
class MulDivUnit_mul_corner_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_mul_corner_seq)
    function new(string name = "MulDivUnit_mul_corner_seq");
        super.new(name);
    endfunction
    task body();
        send(`ALU_MUL,   32'h0,          32'h1234_5678);
        send(`ALU_MUL,   32'h1,          32'hDEAD_BEEF);
        send(`ALU_MUL,   32'hFFFF_FFFF,  32'hFFFF_FFFF);
        send(`ALU_MUL,   32'h7FFF_FFFF,  32'h7FFF_FFFF);
        send(`ALU_MUL,   32'h8000_0000,  32'hFFFF_FFFF);
        send(`ALU_MULH,  32'h7FFF_FFFF,  32'h7FFF_FFFF);
        send(`ALU_MULH,  32'h8000_0000,  32'h8000_0000);
        send(`ALU_MULH,  32'hFFFF_FFFF,  32'hFFFF_FFFF);
        send(`ALU_MULH,  32'h8000_0000,  32'hFFFF_FFFF);
        send(`ALU_MULH,  32'h1,          32'hABCD_EF01);
        send(`ALU_MULU,  32'hFFFF_FFFF,  32'hFFFF_FFFF);
        send(`ALU_MULU,  32'h8000_0000,  32'h8000_0000);
        send(`ALU_MULSU, 32'hFFFF_FFFF,  32'hFFFF_FFFF);
        send(`ALU_MULSU, 32'h8000_0000,  32'h0000_0001);
    endtask
endclass


// ================================================================
// Division corner cases
// ================================================================
class MulDivUnit_div_corner_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_div_corner_seq)
    function new(string name = "MulDivUnit_div_corner_seq");
        super.new(name);
    endfunction
    task body();
        send(`ALU_DIV,  32'hABCD_1234,  32'h0);
        send(`ALU_DIVU, 32'hABCD_1234,  32'h0);
        send(`ALU_REM,  32'hABCD_1234,  32'h0);
        send(`ALU_REMU, 32'hABCD_1234,  32'h0);
        send(`ALU_DIV,  32'h8000_0000,  32'hFFFF_FFFF);
        send(`ALU_REM,  32'h8000_0000,  32'hFFFF_FFFF);
        send(`ALU_DIV,  32'h0,          32'h5);
        send(`ALU_DIVU, 32'h0,          32'h5);
        send(`ALU_REM,  32'h0,          32'h5);
        send(`ALU_REMU, 32'h0,          32'h5);
        send(`ALU_DIV,  32'h7FFF_FFFF,  32'h1);
        send(`ALU_DIVU, 32'hFFFF_FFFF,  32'h1);
        send(`ALU_REM,  32'h7FFF_FFFF,  32'h1);
        send(`ALU_REMU, 32'hFFFF_FFFF,  32'h1);
        send(`ALU_DIV,  32'hABCD_EF01,  32'hABCD_EF01);
        send(`ALU_DIVU, 32'hABCD_EF01,  32'hABCD_EF01);
        send(`ALU_REM,  32'hABCD_EF01,  32'hABCD_EF01);
        send(`ALU_REMU, 32'hABCD_EF01,  32'hABCD_EF01);
        send(`ALU_DIVU, 32'h3,           32'hFF00_0000);
        send(`ALU_REMU, 32'h3,           32'hFF00_0000);
        send(`ALU_DIV,  32'hFFFF_FFFD,   32'h5);
        send(`ALU_REM,  32'hFFFF_FFFD,   32'h5);
        send(`ALU_DIV,  32'd100,          32'd7);
        send(`ALU_DIVU, 32'd100,          32'd7);
        send(`ALU_REM,  32'd100,          32'd7);
        send(`ALU_REMU, 32'd100,          32'd7);
        send(`ALU_DIV,  32'hFFFF_FF9C,    32'd7);
        send(`ALU_REM,  32'hFFFF_FF9C,    32'd7);
    endtask
endclass


// ================================================================
// TC36: Back-to-back all 8 ops x 50 rounds
// ================================================================
class MulDivUnit_backtoback_all8_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_backtoback_all8_seq)
    int unsigned n_rounds = 50;
    function new(string name = "MulDivUnit_backtoback_all8_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0] ops[8];
        ops[0] = `ALU_MUL;   ops[1] = `ALU_MULH;
        ops[2] = `ALU_MULSU; ops[3] = `ALU_MULU;
        ops[4] = `ALU_DIV;   ops[5] = `ALU_DIVU;
        ops[6] = `ALU_REM;   ops[7] = `ALU_REMU;
        repeat (n_rounds) begin
            foreach (ops[i])
                send(ops[i], $urandom(), $urandom_range(1, 32'hFFFF_FFFF));
        end
    endtask
endclass


// ================================================================
// TC37: Divide-by-zero burst
// ================================================================
class MulDivUnit_div_zero_burst_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_div_zero_burst_seq)
    int unsigned n_txns = 100;
    function new(string name = "MulDivUnit_div_zero_burst_seq");
        super.new(name);
    endfunction
    task body();
        logic [5:0] div_ops[4];
        logic [5:0] op;
        div_ops[0] = `ALU_DIV;  div_ops[1] = `ALU_DIVU;
        div_ops[2] = `ALU_REM;  div_ops[3] = `ALU_REMU;
        repeat (n_txns) begin
            op = div_ops[$urandom_range(0,3)];
            send(op, $urandom(), 32'h0);
        end
    endtask
endclass


// ================================================================
// TC38: Stress
// ================================================================
class MulDivUnit_stress_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_stress_seq)
    int unsigned n_txns = 2000;
    function new(string name = "MulDivUnit_stress_seq");
        super.new(name);
    endfunction
    task body();
        MulDivUnit_seq_item item;
        repeat (n_txns) begin
            item = MulDivUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with { rst_n == 1'b1; })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass


// ================================================================
// Full regression
// ================================================================
class MulDivUnit_regression_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_regression_seq)
    function new(string name = "MulDivUnit_regression_seq");
        super.new(name);
    endfunction

    task run_child(uvm_sequence_base seq);
        seq.start(m_sequencer);
    endtask

    task body();
        run_child(MulDivUnit_reset_seq::type_id::create("init_rst"));
        run_child(MulDivUnit_sanity_seq::type_id::create("sanity"));
        run_child(MulDivUnit_directed_seq::type_id::create("directed"));
        run_child(MulDivUnit_reset_mid_op_seq::type_id::create("rst_mid"));
        run_child(MulDivUnit_backtoback_block_seq::type_id::create("bb_block"));
        run_child(MulDivUnit_pure_rand_seq::type_id::create("pure_rand"));
        run_child(MulDivUnit_rand_seq::type_id::create("crv"));
        run_child(MulDivUnit_div_heavy_seq::type_id::create("div_heavy"));
        run_child(MulDivUnit_mul_extreme_seq::type_id::create("mul_extreme"));
        run_child(MulDivUnit_corner_seq::type_id::create("corner"));
        run_child(MulDivUnit_error_seq::type_id::create("error"));
        run_child(MulDivUnit_backtoback_all8_seq::type_id::create("bb_all8"));
        run_child(MulDivUnit_div_zero_burst_seq::type_id::create("div0_burst"));
        run_child(MulDivUnit_stress_seq::type_id::create("stress"));
    endtask
endclass

`endif


// ================================================================
// Coverage boost sequences - added to hit remaining gaps
// ================================================================

// TC_COV1: Hit alu_ctrl bit[4] toggle
class MulDivUnit_bit4_toggle_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_bit4_toggle_seq)
    function new(string name = "MulDivUnit_bit4_toggle_seq");
        super.new(name);
    endfunction
    task body();
        send(`ALU_MUL,   32'd7,          32'd11);
        send(`ALU_DIVU,  32'd100,         32'd7);
        send(`ALU_DIV,   32'd50,          32'd3);
        send(`ALU_MULU,  32'h1234_5678,  32'h9ABC_DEF0);
        send(`ALU_REM,   32'd99,          32'd7);
        send(`ALU_MULSU, 32'h7FFF_FFFF,  32'd5);
        send(`ALU_MULH,  32'd13,          32'd17);
        send(`ALU_DIVU,  32'hFFFF_FFFF,  32'h1000_0000);
        send(`ALU_REMU,  32'd200,         32'd13);
        send(`ALU_MULU,  32'h8000_0001,  32'h0000_0003);
    endtask
endclass


// TC_COV2: Mid-operation reset to hit C_rst_busy cover point
class MulDivUnit_mid_op_rst_busy_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_mid_op_rst_busy_seq)
    function new(string name = "MulDivUnit_mid_op_rst_busy_seq");
        super.new(name);
    endfunction
    task body();
        MulDivUnit_seq_item op_item, rst_item;

        op_item = MulDivUnit_seq_item::type_id::create("op_item");
        start_item(op_item);
        op_item.constraint_mode(0);
        if (!op_item.randomize() with {
            rst_n    == 1'b1;
            alu_ctrl == `ALU_MUL;
            rd_1     == 32'h1234_5678;
            rd_2     == 32'h8765_4321;
        }) `uvm_fatal("SEQ", "op randomize failed")
        finish_item(op_item);

        rst_item = MulDivUnit_seq_item::type_id::create("rst_item");
        start_item(rst_item);
        rst_item.constraint_mode(0);
        if (!rst_item.randomize() with {
            rst_n    == 1'b0;
            alu_ctrl == 6'h0;
            rd_1     == 32'h0;
            rd_2     == 32'h0;
        }) `uvm_fatal("SEQ", "rst randomize failed")
        finish_item(rst_item);

        op_item = MulDivUnit_seq_item::type_id::create("op_item2");
        start_item(op_item);
        op_item.constraint_mode(0);
        if (!op_item.randomize() with {
            rst_n    == 1'b1;
            alu_ctrl == `ALU_DIV;
            rd_1     == 32'hDEAD_BEEF;
            rd_2     == 32'h0000_0007;
        }) `uvm_fatal("SEQ", "op2 randomize failed")
        finish_item(op_item);

        rst_item = MulDivUnit_seq_item::type_id::create("rst_item2");
        start_item(rst_item);
        rst_item.constraint_mode(0);
        if (!rst_item.randomize() with {
            rst_n    == 1'b0;
            alu_ctrl == 6'h0;
            rd_1     == 32'h0;
            rd_2     == 32'h0;
        }) `uvm_fatal("SEQ", "rst2 randomize failed")
        finish_item(rst_item);
    endtask
endclass


// TC_COV3: Idle cycles to hit MISSING_ELSE (no op, not busy)
class MulDivUnit_idle_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_idle_seq)
    function new(string name = "MulDivUnit_idle_seq");
        super.new(name);
    endfunction
    task body();
        send(`ALU_ADD,  32'hAAAA_AAAA, 32'h5555_5555);
        send(`ALU_SUB,  32'h1234_5678, 32'h8765_4321);
        send(`ALU_AND,  32'hFFFF_0000, 32'h0000_FFFF);
        send(`ALU_OR,   32'h1234_5678, 32'hABCD_EF01);
        send(`ALU_XOR,  32'hDEAD_BEEF, 32'hCAFE_BABE);
        send(`ALU_MUL,  32'd7,         32'd8);
        send(`ALU_DIV,  32'd100,       32'd3);
    endtask
endclass

// ================================================================
// Branch coverage boost — hits every uncovered DUT branch
// ================================================================
class MulDivUnit_branch_cover_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_branch_cover_seq)
    function new(string name = "MulDivUnit_branch_cover_seq");
        super.new(name);
    endfunction
    task body();
        send(`ALU_MULH, 32'h8000_0000, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'hDEAD_BEEF, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'h7FFF_FFFF, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'h0000_0005, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'h8000_0000);
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'hCAFE_BABE);
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'h7FFF_FFFF);
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'h0000_0007);
        send(`ALU_MULH, 32'h0000_0001, 32'h8000_0000);
        send(`ALU_MULH, 32'h0000_0001, 32'h7FFF_FFFF);
        send(`ALU_MULH, 32'h8000_0000, 32'h0000_0001);
        send(`ALU_MULH, 32'h7FFF_FFFF, 32'h0000_0001);
        send(`ALU_MULU, 32'h0000_0001, 32'hFFFF_FFFF);
        send(`ALU_MULU, 32'hFFFF_FFFF, 32'h0000_0001);
        send(`ALU_MULSU, 32'h8000_0000, 32'h0000_0001);
        send(`ALU_MULSU, 32'hDEAD_BEEF, 32'h0000_0001);
        send(`ALU_MULSU, 32'h0000_0001, 32'h0000_0001);
        send(`ALU_MULSU, 32'h7FFF_FFFF, 32'h0000_0001);
        send(`ALU_MULSU, 32'h0000_0001, 32'hFFFF_FFFF);
        send(`ALU_MULSU, 32'h0000_0001, 32'h1234_5678);
        send(`ALU_MULH, 32'h1234_5678, 32'hDEAD_BEEF);
        send(`ALU_MULH, 32'hDEAD_BEEF, 32'h1234_5678);
        send(`ALU_MULH, 32'h1234_5678, 32'h0000_1234);
        send(`ALU_MULH, 32'hDEAD_BEEF, 32'hCAFE_BABE);
        send(`ALU_MULSU, 32'hDEAD_BEEF, 32'h1234_5678);
        send(`ALU_MULSU, 32'h8000_0001, 32'hFFFF_FFFF);
        send(`ALU_MULSU, 32'h1234_5678, 32'hDEAD_BEEF);
        send(`ALU_MULSU, 32'h7FFF_FFFF, 32'hFFFF_FFFF);
        send(`ALU_DIV,  32'hFFFF_FFFD, 32'h0000_0007);
        send(`ALU_DIV,  32'h0000_0003, 32'hFFFF_FFF9);
        send(`ALU_DIV,  32'hFFFF_FFFB, 32'h0000_000F);
        send(`ALU_REM,  32'hFFFF_FFFB, 32'h0000_0007);
        send(`ALU_REM,  32'h0000_0003, 32'hFFFF_FFF9);
        send(`ALU_REM,  32'hFFFF_FFFD, 32'h0000_000F);
        send(`ALU_DIV,  32'hFFFF_FF9C, 32'h0000_0007);
        send(`ALU_DIV,  32'h0000_0064, 32'hFFFF_FFF9);
        send(`ALU_DIV,  32'h0000_0064, 32'h0000_0007);
        send(`ALU_DIV,  32'hFFFF_FF9C, 32'hFFFF_FFF9);
        send(`ALU_REM,  32'hFFFF_FF9C, 32'h0000_0007);
        send(`ALU_REM,  32'hDEAD_BEEF, 32'h0000_1234);
        send(`ALU_REM,  32'hFFFF_FFFD, 32'h0000_0003);
        send(`ALU_REM,  32'h8000_0010, 32'h0000_0007);
        send(`ALU_REM,  32'h0000_0064, 32'h0000_0007);
        send(`ALU_REM,  32'h0000_0064, 32'hFFFF_FFF9);
    endtask
endclass

// ================================================================
// Full coverage boost regression
// ================================================================
class MulDivUnit_coverage_boost_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_coverage_boost_seq)
    function new(string name = "MulDivUnit_coverage_boost_seq");
        super.new(name);
    endfunction

    task run_child(uvm_sequence_base seq);
        seq.start(m_sequencer);
    endtask

    task body();
        run_child(MulDivUnit_branch_cover_seq::type_id::create("branch"));
        run_child(MulDivUnit_bit4_toggle_seq::type_id::create("bit4"));
        run_child(MulDivUnit_mid_op_rst_busy_seq::type_id::create("mid_rst"));
        run_child(MulDivUnit_idle_seq::type_id::create("idle"));
        run_child(MulDivUnit_directed_seq::type_id::create("directed2"));
        run_child(MulDivUnit_rand_seq::type_id::create("rand2"));
    endtask
endclass
