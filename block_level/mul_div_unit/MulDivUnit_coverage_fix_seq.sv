`ifndef MULDIVUNIT_COVERAGE_FIX_SEQ_SV
`define MULDIVUNIT_COVERAGE_FIX_SEQ_SV

// ================================================================
// Shared send task macro — included in every directed fix sequence
// ================================================================
`define MD_SEND_TASK \
    task send(logic [5:0] ctrl, logic [31:0] a, logic [31:0] b); \
        MulDivUnit_seq_item item; \
        item = MulDivUnit_seq_item::type_id::create("item"); \
        start_item(item); \
        item.constraint_mode(0); \
        if (!item.randomize() with { \
            alu_ctrl == ctrl; \
            rd_1     == a; \
            rd_2     == b; \
            rst_n    == 1'b1; \
        }) `uvm_fatal("SEQ", "Directed randomization failed") \
        finish_item(item); \
    endtask


// ----------------------------------------------------------------
// Fix 1: MULH shortcuts — all four rd==-1 inner branches
// ----------------------------------------------------------------
class MulDivUnit_mulh_neg1_branch_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_mulh_neg1_branch_seq)
    `MD_SEND_TASK
    function new(string name = "MulDivUnit_mulh_neg1_branch_seq");
        super.new(name);
    endfunction
    task body();
        // rd_2==-1, rd_1 NEGATIVE -> result = ZERO_32
        send(`ALU_MULH, 32'h8000_0000, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'hDEAD_BEEF, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'hFFFF_FF00, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'hC000_0000, 32'hFFFF_FFFF);
        // rd_2==-1, rd_1 POSITIVE -> result = NEG_ONE_32
        send(`ALU_MULH, 32'h0000_0001, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'h7FFF_FFFF, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'h0000_0064, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'h1234_5678, 32'hFFFF_FFFF);
        // rd_1==-1, rd_2 NEGATIVE -> result = ZERO_32
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'h8000_0000);
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'hCAFE_BABE);
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'hF000_0000);
        // rd_1==-1, rd_2 POSITIVE -> result = NEG_ONE_32
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'h7FFF_FFFF);
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'h0000_0007);
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'h1234_5678);
    endtask
endclass


// ----------------------------------------------------------------
// Fix 2: MULH/MULU/MULSU shortcut with operand==1
// Hits rd_1==1 vs rd_2==1 inner branches
// ----------------------------------------------------------------
class MulDivUnit_one_operand_branch_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_one_operand_branch_seq)
    `MD_SEND_TASK
    function new(string name = "MulDivUnit_one_operand_branch_seq");
        super.new(name);
    endfunction
    task body();
        // MULU rd_1==1 -> upper = 0
        send(`ALU_MULU, 32'h0000_0001, 32'hFFFF_FFFF);
        send(`ALU_MULU, 32'h0000_0001, 32'h8000_0000);
        send(`ALU_MULU, 32'h0000_0001, 32'hDEAD_BEEF);
        // MULU rd_2==1 -> upper = 0
        send(`ALU_MULU, 32'hFFFF_FFFF, 32'h0000_0001);
        send(`ALU_MULU, 32'h8000_0000, 32'h0000_0001);
        send(`ALU_MULU, 32'hDEAD_BEEF, 32'h0000_0001);
        // MULH rd_1==1: sign extend rd_2
        send(`ALU_MULH, 32'h0000_0001, 32'h8000_0000);
        send(`ALU_MULH, 32'h0000_0001, 32'h7FFF_FFFF);
        send(`ALU_MULH, 32'h0000_0001, 32'hDEAD_BEEF);
        send(`ALU_MULH, 32'h0000_0001, 32'h0000_00FF);
        // MULH rd_2==1: sign extend rd_1
        send(`ALU_MULH, 32'h8000_0000, 32'h0000_0001);
        send(`ALU_MULH, 32'h7FFF_FFFF, 32'h0000_0001);
        send(`ALU_MULH, 32'hCAFE_BABE, 32'h0000_0001);
        send(`ALU_MULH, 32'h0000_0064, 32'h0000_0001);
        // MULSU rd_2==1, rd_1 NEGATIVE -> sign extend
        send(`ALU_MULSU, 32'h8000_0000, 32'h0000_0001);
        send(`ALU_MULSU, 32'hFFFF_FFFF, 32'h0000_0001);
        send(`ALU_MULSU, 32'hDEAD_BEEF, 32'h0000_0001);
        // MULSU rd_2==1, rd_1 POSITIVE -> ZERO_32
        send(`ALU_MULSU, 32'h7FFF_FFFF, 32'h0000_0001);
        send(`ALU_MULSU, 32'h0000_0064, 32'h0000_0001);
        // MULSU rd_1==1 -> ZERO_32
        send(`ALU_MULSU, 32'h0000_0001, 32'hFFFF_FFFF);
        send(`ALU_MULSU, 32'h0000_0001, 32'h8000_0000);
        send(`ALU_MULSU, 32'h0000_0001, 32'h1234_5678);
    endtask
endclass


// ----------------------------------------------------------------
// Fix 3: Division execution branches
// temp_remainder[32] both paths + all negate_remainder combos
// ----------------------------------------------------------------
class MulDivUnit_div_branch_cover_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_div_branch_cover_seq)
    `MD_SEND_TASK
    function new(string name = "MulDivUnit_div_branch_cover_seq");
        super.new(name);
    endfunction
    task body();
        // temp_remainder[32]=0 mid-loop (subtract succeeds)
        send(`ALU_DIV,  32'd6,           32'd2);
        send(`ALU_DIV,  32'd15,          32'd3);
        send(`ALU_DIVU, 32'd255,         32'd5);
        send(`ALU_DIVU, 32'd1024,        32'd4);
        send(`ALU_REM,  32'd17,          32'd5);
        send(`ALU_REMU, 32'd100,         32'd7);
        send(`ALU_DIVU, 32'd3,           32'd2);
        // negate_remainder=1, temp_remainder[32]=1 (restore path)
        send(`ALU_REM,  32'hFFFF_FF9C,   32'h0000_0007);
        send(`ALU_REM,  32'hDEAD_BEEF,   32'h0000_1000);
        send(`ALU_REM,  32'h8000_0001,   32'h0000_0011);
        send(`ALU_REM,  32'hFFFF_FFEF,   32'h0000_000B);
        // negate_remainder=1, temp_remainder[32]=0 (no restore)
        send(`ALU_REM,  32'hFFFF_FFFC,   32'h0000_0002);
        send(`ALU_REM,  32'hFFFF_FF9C,   32'h0000_0004);
        send(`ALU_REM,  32'hFFFF_FFF6,   32'h0000_0005);
        send(`ALU_REM,  32'hC000_0000,   32'h0000_0008);
        // negate_remainder=0, temp_remainder[32]=0
        send(`ALU_REM,  32'd100,          32'd7);
        send(`ALU_REM,  32'd255,          32'd16);
        send(`ALU_REM,  32'd1000,         32'd33);
        // negate_remainder=0, temp_remainder[32]=1 (restore)
        send(`ALU_REM,  32'd13,           32'd7);
        send(`ALU_REM,  32'd3,            32'd2);
        send(`ALU_REM,  32'd11,           32'd6);
    endtask
endclass


// ----------------------------------------------------------------
// Fix 4: Signed magnitude comparison — abs_rd1 < abs_rd2
// ----------------------------------------------------------------
class MulDivUnit_signed_mag_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_signed_mag_seq)
    `MD_SEND_TASK
    function new(string name = "MulDivUnit_signed_mag_seq");
        super.new(name);
    endfunction
    task body();
        // DIV: both negative, |rd_1| < |rd_2|
        send(`ALU_DIV,  32'hFFFF_FFFE,   32'h8000_0000);
        send(`ALU_DIV,  32'hFFFF_FFFD,   32'hFFFF_FFF0);
        send(`ALU_DIV,  32'hFFFF_FF00,   32'h8000_0010);
        // DIV: rd_1 positive, rd_2 negative, |rd_1| < |rd_2|
        send(`ALU_DIV,  32'h0000_0003,   32'hFFFF_FFFB);
        send(`ALU_DIV,  32'h0000_00FF,   32'hFFFF_0000);
        // DIV: rd_1 negative, rd_2 positive, |rd_1| < rd_2
        send(`ALU_DIV,  32'hFFFF_FFFD,   32'h0000_0007);
        send(`ALU_DIV,  32'hFFFF_FFEF,   32'h0000_0064);
        send(`ALU_DIV,  32'hFFFF_FF00,   32'h0000_0200);
        // REM: same combos, result is rd_1
        send(`ALU_REM,  32'hFFFF_FFFE,   32'h8000_0000);
        send(`ALU_REM,  32'hFFFF_FFFD,   32'hFFFF_FFF0);
        send(`ALU_REM,  32'h0000_0003,   32'hFFFF_FFFB);
        send(`ALU_REM,  32'hFFFF_FFFD,   32'h0000_0007);
        send(`ALU_REM,  32'hFFFF_FFEF,   32'h0000_0064);
    endtask
endclass


// ----------------------------------------------------------------
// Fix 5: negate_mul_result path in MULSU/MULH/MUL at count==31
// ----------------------------------------------------------------
class MulDivUnit_mul_negate_exec_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_mul_negate_exec_seq)
    `MD_SEND_TASK
    function new(string name = "MulDivUnit_mul_negate_exec_seq");
        super.new(name);
    endfunction
    task body();
        // MULSU: rd_1 negative (negate_mul_result=1), full 32-cycle loop
        send(`ALU_MULSU, 32'hDEAD_BEEF,  32'h0000_0007);
        send(`ALU_MULSU, 32'hFFFF_FFFE,  32'h0000_0064);
        send(`ALU_MULSU, 32'h8000_0001,  32'hFFFF_FFFE);
        send(`ALU_MULSU, 32'hC0C0_C0C0,  32'h3F3F_3F3F);
        send(`ALU_MULSU, 32'hFFFF_0000,  32'h0000_FFFF);
        // MULSU: rd_1 positive (negate_mul_result=0), full loop
        send(`ALU_MULSU, 32'h1234_5678,  32'hDEAD_BEEF);
        send(`ALU_MULSU, 32'h7FFF_FFFE,  32'hFFFE_0000);
        send(`ALU_MULSU, 32'h0000_0064,  32'h0000_0064);
        // MULH: opposite signs (negate_mul_result=1), full loop
        send(`ALU_MULH,  32'h1234_5678,  32'hDEAD_BEEF);
        send(`ALU_MULH,  32'hDEAD_BEEF,  32'h1234_5678);
        send(`ALU_MULH,  32'h7FFF_FFFE,  32'hFFFF_FFFE);
        send(`ALU_MULH,  32'h0000_00FF,  32'hFFFF_FF00);
        // MULH: same signs (negate_mul_result=0), full loop
        send(`ALU_MULH,  32'h1234_5678,  32'h0000_1234);
        send(`ALU_MULH,  32'hDEAD_BEEF,  32'hCAFE_BABE);
        send(`ALU_MULH,  32'h7FFF_FFFE,  32'h0000_0064);
        // MUL: opposite signs -> negate
        send(`ALU_MUL,   32'h1234_5678,  32'hDEAD_BEEF);
        send(`ALU_MUL,   32'hDEAD_BEEF,  32'h1234_5678);
        // MUL: same signs -> no negate
        send(`ALU_MUL,   32'h0000_0064,  32'h0000_0007);
        send(`ALU_MUL,   32'hFFFF_FFFE,  32'hFFFF_FFFD);
    endtask
endclass


// ----------------------------------------------------------------
// Fix 6: C_rst_busy — reset while md_busy=1
// ----------------------------------------------------------------
class MulDivUnit_rst_while_busy_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_rst_while_busy_seq)
    function new(string name = "MulDivUnit_rst_while_busy_seq");
        super.new(name);
    endfunction
    task body();
        MulDivUnit_seq_item op_item, rst_item;
        repeat(4) begin
            // Long MUL op (non-shortcut, takes 32 cycles)
            op_item = MulDivUnit_seq_item::type_id::create("op_item");
            start_item(op_item);
            op_item.constraint_mode(0);
            if (!op_item.randomize() with {
                rst_n    == 1'b1;
                alu_ctrl == `ALU_MUL;
                rd_1     == 32'hDEAD_BEEF;
                rd_2     == 32'hCAFE_BABE;
            }) `uvm_fatal("SEQ", "op randomize failed")
            finish_item(op_item);
            // Reset immediately after — lands while md_busy=1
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
            // Same for DIV
            op_item = MulDivUnit_seq_item::type_id::create("div_item");
            start_item(op_item);
            op_item.constraint_mode(0);
            if (!op_item.randomize() with {
                rst_n    == 1'b1;
                alu_ctrl == `ALU_DIV;
                rd_1     == 32'h1234_5678;
                rd_2     == 32'h0000_0007;
            }) `uvm_fatal("SEQ", "div randomize failed")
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
        end
    endtask
endclass

class MulDivUnit_negate_path_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_negate_path_seq)
    `MD_SEND_TASK
    function new(string name = "MulDivUnit_negate_path_seq");
        super.new(name);
    endfunction
    task body();
        // ── ALU_MUL negate_mul_result=1: rd_1 positive, rd_2 negative
        // Must NOT hit any shortcut: no zero, no one, no -1
        // rd_1=positive, rd_2=negative, both non-special
        send(`ALU_MUL,   32'h0000_0064,  32'hFFFF_FF9C); // 100 × -100
        send(`ALU_MUL,   32'h1234_5678,  32'hFEDC_BA98); // pos × neg
        send(`ALU_MUL,   32'h0000_0007,  32'hFFFF_FFF9); // 7 × -7
        send(`ALU_MUL,   32'h7FFF_FFFE,  32'hFFFF_FFFE); // large pos × neg
        // rd_1 negative, rd_2 positive
        send(`ALU_MUL,   32'hFFFF_FF9C,  32'h0000_0064); // -100 × 100
        send(`ALU_MUL,   32'hFEDC_BA98,  32'h1234_5678); // neg × pos

        // ── ALU_MULSU negate_mul_result=1: rd_1 negative, non-shortcut
        // rd_1 negative (not -1, not 0), rd_2 non-special (not 0, not 1)
        send(`ALU_MULSU, 32'hFFFF_FF9C,  32'h0000_0064); // -100 × 100
        send(`ALU_MULSU, 32'hFEDC_BA98,  32'h1234_5678); // neg × large
        send(`ALU_MULSU, 32'hFFFF_FFFE,  32'h0000_0064); // -2 × 100
        send(`ALU_MULSU, 32'h8000_0002,  32'h0000_0003); // near INT_MIN × 3
        send(`ALU_MULSU, 32'hC000_0000,  32'h4000_0000); // neg × pos

        // ── ALU_MULH negate_mul_result=1: opposite signs, non-shortcut
        // rd_1 positive, rd_2 negative (not -1)
        send(`ALU_MULH,  32'h0000_0064,  32'hFFFF_FF9C); // 100 × -100
        send(`ALU_MULH,  32'h1234_5678,  32'hFEDC_BA98); // pos × neg
        send(`ALU_MULH,  32'h7FFF_FFFE,  32'hFFFF_FFFE); // large pos × neg
        // rd_1 negative, rd_2 positive (not 1)
        send(`ALU_MULH,  32'hFFFF_FF9C,  32'h0000_0064); // -100 × 100
        send(`ALU_MULH,  32'hFEDC_BA98,  32'h1234_5678); // neg × pos
        send(`ALU_MULH,  32'h8000_0002,  32'h0000_0003); // near INT_MIN × 3
    endtask
endclass

// ----------------------------------------------------------------
// Fix 7: A10 / C_ctrl_held_across_completion — hold alu_ctrl on the
// SAME op across the busy->idle edge, so $fell(md_busy) samples
// with alu_ctrl still decoding that op and op_issued still set.
// ----------------------------------------------------------------
class MulDivUnit_ctrl_held_across_completion_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_ctrl_held_across_completion_seq)
    task send_held(logic [5:0] ctrl, logic [31:0] a, logic [31:0] b);
        MulDivUnit_seq_item item;
        // Issue the op once, then re-issue an item with IDENTICAL
        // ctrl/operands back-to-back with no gap, so the driver
        // doesn't deassert alu_ctrl between the op's own completion
        // and the next item pulling it low. Whether this actually
        // lands on the completion edge depends on how the driver
        // ends an item (on md_busy accept vs full deassert) --
        // see note below.
        repeat (2) begin
            item = MulDivUnit_seq_item::type_id::create("item");
            start_item(item);
            item.constraint_mode(0);
            if (!item.randomize() with {
                alu_ctrl == ctrl;
                rd_1     == a;
                rd_2     == b;
                rst_n    == 1'b1;
            }) `uvm_fatal("SEQ", "Directed randomization failed")
            finish_item(item);
        end
    endtask
    function new(string name = "MulDivUnit_ctrl_held_across_completion_seq");
        super.new(name);
    endfunction
    task body();
        // non-special, full 33-cycle-busy ops so there's a real
        // completion edge to hold across
        send_held(`ALU_MUL, 32'h1234_5678, 32'hDEAD_BEEF);
        send_held(`ALU_DIV, 32'd1000,      32'd7);
    endtask
endclass

// ================================================================
// Master fix sequence
// ================================================================
class MulDivUnit_final_coverage_fix_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_final_coverage_fix_seq)
    function new(string name = "MulDivUnit_final_coverage_fix_seq");
        super.new(name);
    endfunction
    task run_child(uvm_sequence_base seq);
        seq.start(m_sequencer);
    endtask
    task body();
        run_child(MulDivUnit_mulh_neg1_branch_seq::type_id::create("mulh_neg1"));
        run_child(MulDivUnit_one_operand_branch_seq::type_id::create("one_op"));
        run_child(MulDivUnit_div_branch_cover_seq::type_id::create("div_branch"));
        run_child(MulDivUnit_signed_mag_seq::type_id::create("signed_mag"));
        run_child(MulDivUnit_mul_negate_exec_seq::type_id::create("mul_negate"));
        run_child(MulDivUnit_negate_path_seq::type_id::create("negate_path"));
        run_child(MulDivUnit_rst_while_busy_seq::type_id::create("rst_busy"));
        run_child(MulDivUnit_req_while_busy_seq::type_id::create("req_while_busy"));
        // NEW — widened op_issued coverage: all 8 opcodes x normal +
        // shortcut branches, held across the full busy window. Drives
        // A13 (op_issued "hold" branch) plus the branch-coverage gap
        // that was left when only MUL/DIV were exercised with hold_req.
        run_child(MulDivUnit_op_issued_full_coverage_seq::type_id::create("op_issued_full_cov"));
    endtask
endclass

`endif
