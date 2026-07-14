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
// ALU_DIVU=40=6'b101000, ALU_MULU=42=6'b101010 have bit[4]=1
// ALU_MUL=35=6'b100011, ALU_DIV=36=6'b100100 have bit[4]=0
// Need to toggle between ops with bit4=1 and bit4=0
class MulDivUnit_bit4_toggle_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_bit4_toggle_seq)
    function new(string name = "MulDivUnit_bit4_toggle_seq");
        super.new(name);
    endfunction
    task body();
        // bit[4]=1: DIVU(40), MULU(42), MULSU(41)
        // bit[4]=0: MUL(35), DIV(36), REM(37), REMU(38), MULH(39)
        // Alternate to force 0->1 and 1->0 transitions on bit[4]
        send(`ALU_MUL,   32'd7,          32'd11);         // bit4=0
        send(`ALU_DIVU,  32'd100,         32'd7);          // bit4=1
        send(`ALU_DIV,   32'd50,          32'd3);          // bit4=0
        send(`ALU_MULU,  32'h1234_5678,  32'h9ABC_DEF0);  // bit4=1
        send(`ALU_REM,   32'd99,          32'd7);          // bit4=0
        send(`ALU_MULSU, 32'h7FFF_FFFF,  32'd5);          // bit4=1
        send(`ALU_MULH,  32'd13,          32'd17);         // bit4=0
        send(`ALU_DIVU,  32'hFFFF_FFFF,  32'h1000_0000);  // bit4=1
        send(`ALU_REMU,  32'd200,         32'd13);         // bit4=0
        send(`ALU_MULU,  32'h8000_0001,  32'h0000_0003);  // bit4=1
    endtask
endclass


// TC_COV2: Mid-operation reset to hit C_rst_busy cover point
// Issues a normal op then immediately resets while busy is high
class MulDivUnit_mid_op_rst_busy_seq extends uvm_sequence #(MulDivUnit_seq_item);
    `uvm_object_utils(MulDivUnit_mid_op_rst_busy_seq)
    function new(string name = "MulDivUnit_mid_op_rst_busy_seq");
        super.new(name);
    endfunction
    task body();
        MulDivUnit_seq_item op_item, rst_item;

        // Issue a normal op that will take 32 cycles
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

        // Immediately send reset - driver will pulse rst_n=0
        // This fires while DUT is still busy (C_rst_busy cover)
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

        // Issue DIV mid-op reset too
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
// Just send non-MD opcodes to create idle cycles
class MulDivUnit_idle_seq extends MulDivUnit_directed_base_seq;
    `uvm_object_utils(MulDivUnit_idle_seq)
    function new(string name = "MulDivUnit_idle_seq");
        super.new(name);
    endfunction
    task body();
        // Non-MD opcodes - DUT ignores them, creates MISSING_ELSE idle cycles
        send(`ALU_ADD,  32'hAAAA_AAAA, 32'h5555_5555);
        send(`ALU_SUB,  32'h1234_5678, 32'h8765_4321);
        send(`ALU_AND,  32'hFFFF_0000, 32'h0000_FFFF);
        send(`ALU_OR,   32'h1234_5678, 32'hABCD_EF01);
        send(`ALU_XOR,  32'hDEAD_BEEF, 32'hCAFE_BABE);
        // Follow with valid ops to confirm DUT still works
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
        // ── MULH rd_2==-1: rd_1 negative → ZERO_32
        send(`ALU_MULH, 32'h8000_0000, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'hDEAD_BEEF, 32'hFFFF_FFFF);
        // ── MULH rd_2==-1: rd_1 positive → NEG_ONE_32
        send(`ALU_MULH, 32'h7FFF_FFFF, 32'hFFFF_FFFF);
        send(`ALU_MULH, 32'h0000_0005, 32'hFFFF_FFFF);
        // ── MULH rd_1==-1: rd_2 negative → ZERO_32
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'h8000_0000);
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'hCAFE_BABE);
        // ── MULH rd_1==-1: rd_2 positive → NEG_ONE_32
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'h7FFF_FFFF);
        send(`ALU_MULH, 32'hFFFF_FFFF, 32'h0000_0007);
        // ── MULH rd_1==1: sign extend rd_2
        send(`ALU_MULH, 32'h0000_0001, 32'h8000_0000);
        send(`ALU_MULH, 32'h0000_0001, 32'h7FFF_FFFF);
        // ── MULH rd_2==1: sign extend rd_1
        send(`ALU_MULH, 32'h8000_0000, 32'h0000_0001);
        send(`ALU_MULH, 32'h7FFF_FFFF, 32'h0000_0001);
        // ── MULU rd_1==1 or rd_2==1 → upper bits = 0
        send(`ALU_MULU, 32'h0000_0001, 32'hFFFF_FFFF);
        send(`ALU_MULU, 32'hFFFF_FFFF, 32'h0000_0001);
        // ── MULSU rd_2==1: rd_1 negative → sign extend
        send(`ALU_MULSU, 32'h8000_0000, 32'h0000_0001);
        send(`ALU_MULSU, 32'hDEAD_BEEF, 32'h0000_0001);
        // ── MULSU rd_2==1: rd_1 positive → zero upper
        send(`ALU_MULSU, 32'h0000_0001, 32'h0000_0001);
        send(`ALU_MULSU, 32'h7FFF_FFFF, 32'h0000_0001);
        // ── MULSU rd_1==1
        send(`ALU_MULSU, 32'h0000_0001, 32'hFFFF_FFFF);
        send(`ALU_MULSU, 32'h0000_0001, 32'h1234_5678);
        // ── MULH negate=1 (opposite signs)
        send(`ALU_MULH, 32'h1234_5678, 32'hDEAD_BEEF);
        send(`ALU_MULH, 32'hDEAD_BEEF, 32'h1234_5678);
        // ── MULH negate=0 (same signs)
        send(`ALU_MULH, 32'h1234_5678, 32'h0000_1234);
        send(`ALU_MULH, 32'hDEAD_BEEF, 32'hCAFE_BABE);
        // ── MULSU negate=1 (rd_1 negative)
        send(`ALU_MULSU, 32'hDEAD_BEEF, 32'h1234_5678);
        send(`ALU_MULSU, 32'h8000_0001, 32'hFFFF_FFFF);
        // ── MULSU negate=0 (rd_1 positive)
        send(`ALU_MULSU, 32'h1234_5678, 32'hDEAD_BEEF);
        send(`ALU_MULSU, 32'h7FFF_FFFF, 32'hFFFF_FFFF);
        // ── DIV abs_rd1 < abs_rd2 → quotient=0
        send(`ALU_DIV,  32'hFFFF_FFFD, 32'h0000_0007);
        send(`ALU_DIV,  32'h0000_0003, 32'hFFFF_FFF9);
        send(`ALU_DIV,  32'hFFFF_FFFB, 32'h0000_000F);
        // ── REM abs_rd1 < abs_rd2 → remainder=rd_1
        send(`ALU_REM,  32'hFFFF_FFFB, 32'h0000_0007);
        send(`ALU_REM,  32'h0000_0003, 32'hFFFF_FFF9);
        send(`ALU_REM,  32'hFFFF_FFFD, 32'h0000_000F);
        // ── DIV negate_quotient=1 (opposite signs)
        send(`ALU_DIV,  32'hFFFF_FF9C, 32'h0000_0007);
        send(`ALU_DIV,  32'h0000_0064, 32'hFFFF_FFF9);
        // ── DIV negate_quotient=0 (same signs)
        send(`ALU_DIV,  32'h0000_0064, 32'h0000_0007);
        send(`ALU_DIV,  32'hFFFF_FF9C, 32'hFFFF_FFF9);
        // ── REM negate_remainder=1, temp_remainder[32]=1
        send(`ALU_REM,  32'hFFFF_FF9C, 32'h0000_0007);
        send(`ALU_REM,  32'hDEAD_BEEF, 32'h0000_1234);
        // ── REM negate_remainder=1, temp_remainder[32]=0
        send(`ALU_REM,  32'hFFFF_FFFD, 32'h0000_0003);
        send(`ALU_REM,  32'h8000_0010, 32'h0000_0007);
        // ── REM negate_remainder=0 (positive dividend)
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
        // Run more normal ops to ensure full_32 bin gets hit
        run_child(MulDivUnit_directed_seq::type_id::create("directed2"));
        run_child(MulDivUnit_rand_seq::type_id::create("rand2"));
    endtask
endclass
