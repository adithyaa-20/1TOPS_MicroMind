`ifndef ALUUNIT_SEQ_SV
`define ALUUNIT_SEQ_SV

// ---------------------------------------------------------------------------
//  Base sequence (random transactions) + helpers for directed items
// ---------------------------------------------------------------------------
class AluUnit_seq extends uvm_sequence #(AluUnit_seq_item);
    `uvm_object_utils(AluUnit_seq)

    int unsigned num_transactions = 10;

    function new(string name = "AluUnit_seq");
        super.new(name);
    endfunction

    task body();
        AluUnit_seq_item item;
        repeat (num_transactions) begin
            item = AluUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize())
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask

    // Send one fully specified transaction. Fields are assigned directly
    // (no randomize), so it also works for opcodes 43..63 and for DIV/REM
    // with a zero divisor, which the item constraints would otherwise block.
    task do_op(input logic [5:0]  op_c,
               input logic [31:0] a_c,
               input logic [31:0] b_c);
        AluUnit_seq_item it;
        it = AluUnit_seq_item::type_id::create("it");
        start_item(it);
        it.alu_ctrl = op_c;
        it.data_1   = a_c;
        it.data_2   = b_c;
        finish_item(it);
    endtask

    // Eight operand classes used by the sweep sequences
    function logic [31:0] dclass(int unsigned i);
        case (i)
            0:       return 32'h0000_0000;
            1:       return 32'h0000_0001;
            2:       return 32'hFFFF_FFFF;
            3:       return 32'h8000_0000;
            4:       return 32'h7FFF_FFFF;
            5:       return 32'h5555_5555;
            6:       return 32'hAAAA_AAAA;
            default: return 32'h0000_001F;
        endcase
    endfunction
endclass

// ---------------------------------------------------------------------------
//  Sanity sequence: every defined opcode (0..42) once, fixed operands
//  43 transactions
// ---------------------------------------------------------------------------
class AluUnit_sanity_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_sanity_seq)

    function new(string name = "AluUnit_sanity_seq");
        super.new(name);
    endfunction

    task body();
        for (int op = 0; op <= 42; op++)
            do_op(op[5:0], 32'h0000_0010, 32'h0000_0003);
    endtask
endclass

// ---------------------------------------------------------------------------
//  R-Type directed sequence: 10 opcodes x reps random operands (default 500)
// ---------------------------------------------------------------------------
class AluUnit_rtype_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_rtype_seq)

    int unsigned reps = 50;

    function new(string name = "AluUnit_rtype_seq");
        super.new(name);
    endfunction

    task body();
        AluUnit_seq_item item;
        for (int op = 1; op <= 10; op++) begin
            repeat (reps) begin
                item = AluUnit_seq_item::type_id::create($sformatf("rtype_%0d", op));
                start_item(item);
                if (!item.randomize() with { alu_ctrl == op; })
                    `uvm_fatal("SEQ", "Randomization failed")
                finish_item(item);
            end
        end
    endtask
endclass

// ---------------------------------------------------------------------------
//  Branch directed sequence: taken + not_taken for every branch opcode
//  12 transactions
// ---------------------------------------------------------------------------
class AluUnit_branch_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_branch_seq)

    function new(string name = "AluUnit_branch_seq");
        super.new(name);
    endfunction

    task body();
        // BEQ (28) / BNE (29)
        do_op(6'd28, 32'h1234_5678, 32'h1234_5678);
        do_op(6'd28, 32'h1234_5678, 32'h8765_4321);
        do_op(6'd29, 32'h1234_5678, 32'h8765_4321);
        do_op(6'd29, 32'h1234_5678, 32'h1234_5678);

        // BLT (30) / BGE (31) signed
        do_op(6'd30, 32'd1,   32'd200);
        do_op(6'd30, 32'd200, 32'd1);
        do_op(6'd31, 32'd200, 32'd1);
        do_op(6'd31, 32'd1,   32'd200);

        // BLTU (32) / BGEU (33) unsigned
        do_op(6'd32, 32'd1,         32'hFFFF_FFFE);
        do_op(6'd32, 32'hFFFF_FFFE, 32'd1);
        do_op(6'd33, 32'hFFFF_FFFE, 32'd1);
        do_op(6'd33, 32'd1,         32'hFFFF_FFFE);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Biased random sequence
//  Plain random data almost never produces data_1 == data_2 (probability
//  2^-32) or boundary values, so operands are drawn from weighted classes
//  and 30% of the items force equal / +1 / -1 operand pairs.
//  Opcode range is set with op_lo / op_hi.
// ---------------------------------------------------------------------------
class AluUnit_biased_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_biased_seq)

    int unsigned op_lo = 0;
    int unsigned op_hi = 42;

    function new(string name = "AluUnit_biased_seq");
        super.new(name);
    endfunction

    task body();
        AluUnit_seq_item item;
        int unsigned     lo;
        int unsigned     hi;
        int              bias_c;
        lo = op_lo;
        hi = op_hi;
        repeat (num_transactions) begin
            bias_c = $urandom_range(0, 9);
            item = AluUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    alu_ctrl inside {[lo:hi]};
                    data_1 dist {
                        32'h0000_0000 := 10,
                        32'hFFFF_FFFF := 10,
                        32'h8000_0000 := 10,
                        32'h7FFF_FFFF := 10,
                        [32'h0000_0001 : 32'h0000_007F] :/ 10,
                        [32'h0000_0080 : 32'h7FFF_FFFE] :/ 25,
                        [32'h8000_0001 : 32'hFFFF_FFFE] :/ 25
                    };
                    if (bias_c == 0)      data_2 == data_1;
                    else if (bias_c == 1) data_2 == data_1 + 32'd1;
                    else if (bias_c == 2) data_2 == data_1 - 32'd1;
                    else data_2 dist {
                        32'h0000_0000 := 10,
                        32'hFFFF_FFFF := 10,
                        32'h8000_0000 := 10,
                        32'h7FFF_FFFF := 10,
                        [32'h0000_0001 : 32'h0000_007F] :/ 10,
                        [32'h0000_0080 : 32'h7FFF_FFFE] :/ 25,
                        [32'h8000_0001 : 32'hFFFF_FFFE] :/ 25
                    };
                })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ---------------------------------------------------------------------------
//  Opcode x operand-class sweep: opcodes 0..42 x 8 x 8 operand classes
//  2,752 transactions
// ---------------------------------------------------------------------------
class AluUnit_opsweep_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_opsweep_seq)

    function new(string name = "AluUnit_opsweep_seq");
        super.new(name);
    endfunction

    task body();
        for (int op = 0; op <= 42; op++)
            for (int i = 0; i < 8; i++)
                for (int j = 0; j < 8; j++)
                    do_op(op[5:0], dclass(i), dclass(j));
    endtask
endclass

// ---------------------------------------------------------------------------
//  Undefined opcode sweep: opcodes 43..63 x 64 operand pairs
//  1,344 transactions. Expected: alu_result = 0, branch_taken = 0.
// ---------------------------------------------------------------------------
class AluUnit_undef_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_undef_seq)

    function new(string name = "AluUnit_undef_seq");
        super.new(name);
    endfunction

    task body();
        for (int op = 43; op <= 63; op++)
            for (int i = 0; i < 8; i++)
                for (int j = 0; j < 8; j++)
                    do_op(op[5:0], dclass(i), dclass(j));
    endtask
endclass

// ---------------------------------------------------------------------------
//  M-extension stub sweep: opcodes 35..42 x 64 operand pairs, including a
//  zero divisor (blocked in random tests by c_no_div_zero)
//  512 transactions. Expected: alu_result = 0.
// ---------------------------------------------------------------------------
class AluUnit_mext_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_mext_seq)

    function new(string name = "AluUnit_mext_seq");
        super.new(name);
    endfunction

    task body();
        for (int op = 35; op <= 42; op++)
            for (int i = 0; i < 8; i++)
                for (int j = 0; j < 8; j++)
                    do_op(op[5:0], dclass(i), dclass(j));
    endtask
endclass

// ---------------------------------------------------------------------------
//  Shift sequence: SLL SRL SRA SLLI SRLI SRAI
//  - every shift amount 0..31 x 4 data patterns            = 768
//  - upper bits of data_2 set (must be ignored) x 32 amounts = 192
//  960 transactions
// ---------------------------------------------------------------------------
class AluUnit_shift_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_shift_seq)

    function new(string name = "AluUnit_shift_seq");
        super.new(name);
    endfunction

    function logic [5:0] sh_op(int k);
        case (k)
            0:       return 6'd6;    // SLL
            1:       return 6'd7;    // SRL
            2:       return 6'd8;    // SRA
            3:       return 6'd15;   // SLLI
            4:       return 6'd16;   // SRLI
            default: return 6'd17;   // SRAI
        endcase
    endfunction

    function logic [31:0] sh_data(int d);
        case (d)
            0:       return 32'h0000_0001;
            1:       return 32'h8000_0000;
            2:       return 32'hFFFF_FFFF;
            default: return 32'hA5A5_A5A5;
        endcase
    endfunction

    task body();
        logic [31:0] amt;
        for (int k = 0; k < 6; k++) begin
            for (int s = 0; s < 32; s++) begin
                amt = s;
                for (int d = 0; d < 4; d++)
                    do_op(sh_op(k), sh_data(d), amt);
                do_op(sh_op(k), 32'h8000_0001, 32'hFFFF_FFE0 | amt);
            end
        end
    endtask
endclass

// ---------------------------------------------------------------------------
//  Walking-bit sequence: XOR OR AND ADD SUB SLT SLTU
//  32 bit positions x 4 patterns x 7 opcodes = 896 transactions
//  Toggles every data bit and every adder bit-slice in both directions.
// ---------------------------------------------------------------------------
class AluUnit_walk_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_walk_seq)

    function new(string name = "AluUnit_walk_seq");
        super.new(name);
    endfunction

    function logic [5:0] wk_op(int k);
        case (k)
            0:       return 6'd1;    // ADD
            1:       return 6'd2;    // SUB
            2:       return 6'd3;    // XOR
            3:       return 6'd4;    // OR
            4:       return 6'd5;    // AND
            5:       return 6'd9;    // SLT
            default: return 6'd10;   // SLTU
        endcase
    endfunction

    task body();
        logic [31:0] w;
        for (int k = 0; k < 7; k++) begin
            for (int i = 0; i < 32; i++) begin
                w = 32'd1 << i;
                do_op(wk_op(k), w,           32'h0000_0000);
                do_op(wk_op(k), 32'h0000_0000, w);
                do_op(wk_op(k), ~w,          32'hFFFF_FFFF);
                do_op(wk_op(k), 32'hFFFF_FFFF, ~w);
            end
        end
    endtask
endclass

// ---------------------------------------------------------------------------
//  Compare sequence: signed vs unsigned corner pairs for every branch/SLT op
//  12 pairs x 10 opcodes = 120 transactions
// ---------------------------------------------------------------------------
class AluUnit_cmp_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_cmp_seq)

    function new(string name = "AluUnit_cmp_seq");
        super.new(name);
    endfunction

    task cmp_all(input logic [31:0] a_c, input logic [31:0] b_c);
        for (int op = 28; op <= 33; op++)
            do_op(op[5:0], a_c, b_c);        // BEQ BNE BLT BGE BLTU BGEU
        do_op(6'd9,  a_c, b_c);              // SLT
        do_op(6'd10, a_c, b_c);              // SLTU
        do_op(6'd18, a_c, b_c);              // SLTI
        do_op(6'd19, a_c, b_c);              // SLTIU
    endtask

    task body();
        cmp_all(32'hFFFF_FFFF, 32'h0000_0001);
        cmp_all(32'h0000_0001, 32'hFFFF_FFFF);
        cmp_all(32'h8000_0000, 32'h7FFF_FFFF);
        cmp_all(32'h7FFF_FFFF, 32'h8000_0000);
        cmp_all(32'h0000_0000, 32'h8000_0000);
        cmp_all(32'h8000_0000, 32'h0000_0000);
        cmp_all(32'h1234_5678, 32'h1234_5678);
        cmp_all(32'h0000_0000, 32'h0000_0000);
        cmp_all(32'h8000_0000, 32'h8000_0000);
        cmp_all(32'hFFFF_FFFF, 32'hFFFF_FFFF);
        cmp_all(32'hFFFF_FFFE, 32'hFFFF_FFFF);
        cmp_all(32'hFFFF_FFFF, 32'hFFFF_FFFE);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Adder sequence: Kogge-Stone adder shared by
//  ADD / SUB / ADDI / JALR / loads / stores
//  89 directed + num_random constrained random (default 2,000) = 2,089
// ---------------------------------------------------------------------------
class AluUnit_adder_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_adder_seq)

    int unsigned num_random = 2000;

    function new(string name = "AluUnit_adder_seq");
        super.new(name);
    endfunction

    task body();
        AluUnit_seq_item item;
        logic [31:0]     a_v;
        logic [31:0]     b_v;

        // Full-width ripple, signed overflow, carry out
        do_op(`ALU_ADD, 32'hFFFF_FFFF, 32'h0000_0001);
        do_op(`ALU_ADD, 32'h7FFF_FFFF, 32'h0000_0001);
        do_op(`ALU_ADD, 32'hFFFF_FFFF, 32'hFFFF_FFFF);
        do_op(`ALU_ADD, 32'h8000_0000, 32'h8000_0000);
        do_op(`ALU_ADD, 32'h0000_0000, 32'h0000_0000);

        // All-propagate / all-generate patterns
        do_op(`ALU_ADD, 32'h5555_5555, 32'hAAAA_AAAA);
        do_op(`ALU_ADD, 32'hAAAA_AAAA, 32'h5555_5555);
        do_op(`ALU_ADD, 32'h5555_5555, 32'h5555_5555);
        do_op(`ALU_ADD, 32'hAAAA_AAAA, 32'hAAAA_AAAA);

        // Carry crossing byte / half-word boundaries
        do_op(`ALU_ADD, 32'h0000_00FF, 32'h0000_0001);
        do_op(`ALU_ADD, 32'h0000_FFFF, 32'h0000_0001);
        do_op(`ALU_ADD, 32'h00FF_FFFF, 32'h0000_0001);
        do_op(`ALU_ADD, 32'hFFFF_0000, 32'h0001_0000);

        // Walking carry: carry generated at bit i ripples to the MSB
        for (int i = 0; i < 32; i++) begin
            a_v = 32'd1 << i;
            b_v = 32'hFFFF_FFFF << i;
            do_op(`ALU_ADD, a_v, b_v);
        end

        // Subtract: borrow chain, underflow, overflow, zero result
        do_op(`ALU_SUB, 32'h0000_0000, 32'h0000_0001);
        do_op(`ALU_SUB, 32'h8000_0000, 32'h0000_0001);
        do_op(`ALU_SUB, 32'h0000_0000, 32'h8000_0000);
        do_op(`ALU_SUB, 32'h7FFF_FFFF, 32'hFFFF_FFFF);
        do_op(`ALU_SUB, 32'hFFFF_FFFF, 32'hFFFF_FFFF);
        do_op(`ALU_SUB, 32'h1234_5678, 32'h1234_5678);
        do_op(`ALU_SUB, 32'h5555_5555, 32'hAAAA_AAAA);
        for (int i = 1; i < 32; i++) begin
            a_v = 32'd1 << i;
            do_op(`ALU_SUB, a_v, 32'd1);
        end

        // Other users of the adder path: ADDI, JALR, load/store address
        do_op(`ALU_ADDI, 32'hFFFF_FFFF, 32'h0000_0001);
        do_op(`ALU_ADDI, 32'h0000_1000, 32'hFFFF_F800);
        do_op(`ALU_JALR, 32'h0000_1000, 32'h0000_0003);
        do_op(`ALU_JALR, 32'hFFFF_FFFF, 32'h0000_0001);
        do_op(`ALU_LW,   32'h0001_0000, 32'hFFFF_FFFC);
        do_op(`ALU_SW,   32'h0001_0000, 32'h0000_0004);

        // Constrained random on the adder-based opcodes
        repeat (num_random) begin
            item = AluUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                    alu_ctrl inside {6'd1, 6'd2, 6'd11, [6'd20:6'd27], 6'd34};
                })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ---------------------------------------------------------------------------
//  Corner sequence (47 transactions)
// ---------------------------------------------------------------------------
class AluUnit_corner_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_corner_seq)

    function new(string name = "AluUnit_corner_seq");
        super.new(name);
    endfunction

    task body();
        AluUnit_seq_item item;

        // ADD: 0 + 0, overflow
        `uvm_do_with(item, { alu_ctrl==`ALU_ADD; data_1==0; data_2==0; })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_ADD;
            data_1==32'hFFFF_FFFF;
            data_2==32'd1;
        })

        // SUB: result zero, underflow
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SUB;
            data_1==data_2;
        })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SUB;
            data_1==32'd0;
            data_2==32'd1;
        })

        // SLL: shift by 0 and by 31
        `uvm_do_with(item, { alu_ctrl==`ALU_SLL; data_2==0; })
        `uvm_do_with(item, { alu_ctrl==`ALU_SLL; data_2==32'd31; })

        // SRL: shift by 31
        `uvm_do_with(item, { alu_ctrl==`ALU_SRL; data_2==32'd31; })

        // SRA: negative (sign extends) and positive
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SRA;
            data_1[31]==1'b1;
            data_2 inside {[1:31]};
        })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SRA;
            data_1[31]==1'b0;
            data_2 inside {[1:31]};
        })

        // SLT: true / false
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLT;
            data_1==32'hFFFF_FFFF;
            data_2==32'h0000_0001;
        })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLT;
            data_1==32'h0000_0005;
            data_2==32'h0000_0001;
        })

        // SLTU: true / false
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTU;
            data_1==32'h0000_0001;
            data_2==32'hFFFF_FFFF;
        })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTU;
            data_1==32'hFFFF_FFFF;
            data_2==32'h0000_0001;
        })

        // JALR: result is data_1 + data_2 (RTL does not mask bit 0)
        `uvm_do_with(item, {
            alu_ctrl==`ALU_JALR;
            data_1==32'h0000_1000;
            data_2==32'h0000_0003;
        })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_JALR;
            data_1==32'h0000_2000;
            data_2==32'h0000_0000;
        })

        // Default opcode (0)
        `uvm_do_with(item, { alu_ctrl==6'd0; })

        // I-type opcodes
        `uvm_do_with(item, { alu_ctrl==`ALU_ADDI; })
        `uvm_do_with(item, { alu_ctrl==`ALU_XORI; })
        `uvm_do_with(item, { alu_ctrl==`ALU_ORI;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_ANDI; })
        `uvm_do_with(item, { alu_ctrl==`ALU_SLLI; data_2 inside {[0:31]}; })
        `uvm_do_with(item, { alu_ctrl==`ALU_SRLI; data_2 inside {[0:31]}; })
        `uvm_do_with(item, { alu_ctrl==`ALU_SRAI; data_2 inside {[0:31]}; })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTI;
            data_1==32'hFFFF_FFFE;
            data_2==32'd1;
        })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTI;
            data_1==32'd2;
            data_2==32'd1;
        })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTIU;
            data_1==32'd0;
            data_2==32'hFFFF_FFFF;
        })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTIU;
            data_1==32'hFFFF_FFFF;
            data_2==32'd1;
        })

        // Load / store opcodes
        `uvm_do_with(item, { alu_ctrl==`ALU_LB;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_LH;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_LW;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_LBU; })
        `uvm_do_with(item, { alu_ctrl==`ALU_LHU; })
        `uvm_do_with(item, { alu_ctrl==`ALU_SB;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_SH;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_SW;  })

        // M-extension stubs
        `uvm_do_with(item, { alu_ctrl==`ALU_MUL;   })
        `uvm_do_with(item, { alu_ctrl==`ALU_DIV;   })
        `uvm_do_with(item, { alu_ctrl==`ALU_REM;   })
        `uvm_do_with(item, { alu_ctrl==`ALU_REMU;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_MULH;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_DIVU;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_MULSU; })
        `uvm_do_with(item, { alu_ctrl==`ALU_MULU;  })

        // LW / SW: misaligned and aligned effective address
        `uvm_do_with(item, { alu_ctrl==`ALU_LW; (data_1 + data_2) % 4 != 0; })
        `uvm_do_with(item, { alu_ctrl==`ALU_LW; (data_1 + data_2) % 4 == 0; })
        `uvm_do_with(item, { alu_ctrl==`ALU_SW; (data_1 + data_2) % 4 != 0; })
        `uvm_do_with(item, { alu_ctrl==`ALU_SW; (data_1 + data_2) % 4 == 0; })
    endtask
endclass

`endif // ALUUNIT_SEQ_SV
