`ifndef ALUUNIT_SEQ_SV
`define ALUUNIT_SEQ_SV

// ─────────────────────────────────────────────────────────────────────────────
//  Base sequence  (single random transaction)
// ─────────────────────────────────────────────────────────────────────────────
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
endclass

// ─────────────────────────────────────────────────────────────────────────────
//  R-Type directed sequence
// ─────────────────────────────────────────────────────────────────────────────
class AluUnit_rtype_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_rtype_seq)

    function new(string name = "AluUnit_rtype_seq");
        super.new(name);
    endfunction

    task body();
        AluUnit_seq_item item;
        // Walk through every R-type opcode
        foreach_rtype: for (int op = 1; op <= 10; op++) begin
            item = AluUnit_seq_item::type_id::create($sformatf("rtype_%0d", op));
            start_item(item);
            if (!item.randomize() with { alu_ctrl == op; })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ─────────────────────────────────────────────────────────────────────────────
//  Branch directed sequence
// ─────────────────────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────
// ─────────────────────────────────────────────────────────────────────────────
//  Branch directed sequence  (guaranteed taken + not_taken for every opcode)
// ─────────────────────────────────────────────────────────────────────────────
class AluUnit_branch_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_branch_seq)

    function new(string name = "AluUnit_branch_seq");
        super.new(name);
    endfunction

    task body();
        AluUnit_seq_item item;

        // ── BEQ (28): taken when data_1==data_2, not_taken when data_1!=data_2
        item = AluUnit_seq_item::type_id::create("beq_taken");
        start_item(item);
        if (!item.randomize() with { alu_ctrl==6'd28; data_1==data_2; })
            `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

        item = AluUnit_seq_item::type_id::create("beq_not_taken");
        start_item(item);
        if (!item.randomize() with { alu_ctrl==6'd28; data_1!=data_2; })
            `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

        // ── BNE (29): taken when data_1!=data_2, not_taken when data_1==data_2
        item = AluUnit_seq_item::type_id::create("bne_taken");
        start_item(item);
        if (!item.randomize() with { alu_ctrl==6'd29; data_1!=data_2; })
            `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

        item = AluUnit_seq_item::type_id::create("bne_not_taken");
        start_item(item);
        if (!item.randomize() with { alu_ctrl==6'd29; data_1==data_2; })
            `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

        // ── BLT (30): taken when data_1 < data_2 (signed), not_taken when data_1 >= data_2
        item = AluUnit_seq_item::type_id::create("blt_taken");
        start_item(item);
        if (!item.randomize() with {
            alu_ctrl==6'd30;
            data_1 == 32'd1;
            data_2 == 32'd200;
        }) `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

        item = AluUnit_seq_item::type_id::create("blt_not_taken");
        start_item(item);
        if (!item.randomize() with {
            alu_ctrl==6'd30;
            data_1 == 32'd200;
            data_2 == 32'd1;
        }) `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

        // ── BGE (31): taken when data_1 >= data_2 (signed), not_taken when data_1 < data_2
        item = AluUnit_seq_item::type_id::create("bge_taken");
        start_item(item);
        if (!item.randomize() with {
            alu_ctrl==6'd31;
            data_1 == 32'd200;
            data_2 == 32'd1;
        }) `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

        item = AluUnit_seq_item::type_id::create("bge_not_taken");
        start_item(item);
        if (!item.randomize() with {
            alu_ctrl==6'd31;
            data_1 == 32'd1;
            data_2 == 32'd200;
        }) `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

        // ── BLTU (32): taken when data_1 < data_2 (unsigned), not_taken otherwise
        item = AluUnit_seq_item::type_id::create("bltu_taken");
        start_item(item);
        if (!item.randomize() with {
            alu_ctrl==6'd32;
            data_1 == 32'd1;
            data_2 == 32'hFFFF_FFFE;
        }) `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

        item = AluUnit_seq_item::type_id::create("bltu_not_taken");
        start_item(item);
        if (!item.randomize() with {
            alu_ctrl==6'd32;
            data_1 == 32'hFFFF_FFFE;
            data_2 == 32'd1;
        }) `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

        // ── BGEU (33): taken when data_1 >= data_2 (unsigned), not_taken otherwise
        item = AluUnit_seq_item::type_id::create("bgeu_taken");
        start_item(item);
        if (!item.randomize() with {
            alu_ctrl==6'd33;
            data_1 == 32'hFFFF_FFFE;
            data_2 == 32'd1;
        }) `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

        item = AluUnit_seq_item::type_id::create("bgeu_not_taken");
        start_item(item);
        if (!item.randomize() with {
            alu_ctrl==6'd33;
            data_1 == 32'd1;
            data_2 == 32'hFFFF_FFFE;
        }) `uvm_fatal("SEQ","Randomization failed")
        finish_item(item);

    endtask
endclass


// ─────────────────────────────────────────────────────────────
// Fixed corner sequence — correct opcodes from header.vh
// ─────────────────────────────────────────────────────────────
class AluUnit_corner_seq extends AluUnit_seq;
    `uvm_object_utils(AluUnit_corner_seq)

    function new(string name = "AluUnit_corner_seq");
        super.new(name);
    endfunction

    task body();
        AluUnit_seq_item item;

        // ── ADD: 0 + 0 ────────────────────────────────────────
        `uvm_do_with(item, { alu_ctrl==`ALU_ADD; data_1==0; data_2==0; })

        // ── ADD: overflow ─────────────────────────────────────
        `uvm_do_with(item, {
            alu_ctrl==`ALU_ADD;
            data_1==32'hFFFF_FFFF;
            data_2==32'd1;
        })

        // ── SUB: result zero ──────────────────────────────────
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SUB;
            data_1==data_2;
        })

        // ── SUB: underflow ────────────────────────────────────
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SUB;
            data_1==32'd0;
            data_2==32'd1;
        })

        // ── SLL: shift by 0 ───────────────────────────────────
        `uvm_do_with(item, { alu_ctrl==`ALU_SLL; data_2==0; })

        // ── SLL: shift by 31 ──────────────────────────────────
        `uvm_do_with(item, { alu_ctrl==`ALU_SLL; data_2==32'd31; })

        // ── SRL: shift by 31 ──────────────────────────────────
        `uvm_do_with(item, { alu_ctrl==`ALU_SRL; data_2==32'd31; })

        // ── SRA: negative number, sign extends ────────────────
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SRA;
            data_1[31]==1'b1;         // negative
            data_2 inside {[1:31]};
        })

        // ── SRA: positive number (no sign ext) ────────────────
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SRA;
            data_1[31]==1'b0;
            data_2 inside {[1:31]};
        })

        // ── SLT: result = 1 (true) ────────────────────────────
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLT;
            data_1==32'hFFFF_FFFF;   // -1 signed
            data_2==32'h0000_0001;   // +1 signed
        })

        // ── SLT: result = 0 (false) ───────────────────────────
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLT;
            data_1==32'h0000_0005;
            data_2==32'h0000_0001;
        })

        // ── SLTU: result = 1 ──────────────────────────────────
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTU;
            data_1==32'h0000_0001;
            data_2==32'hFFFF_FFFF;
        })

        // ── SLTU: result = 0 ──────────────────────────────────
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTU;
            data_1==32'hFFFF_FFFF;
            data_2==32'h0000_0001;
        })

        // ── JALR: bit[0]=1 before mask ────────────────────────
        `uvm_do_with(item, {
            alu_ctrl==`ALU_JALR;
            data_1==32'h0000_1000;
            data_2==32'h0000_0003;   // sum=0x1003, bit[0]=1 → masked to 0x1002
        })

        // ── JALR: bit[0]=0 already ────────────────────────────
        `uvm_do_with(item, {
            alu_ctrl==`ALU_JALR;
            data_1==32'h0000_2000;
            data_2==32'h0000_0000;
        })

        // ── Default opcode: must not match any ALU_* ──────────
        // ALU_DEFAULT=0 hits the default: case arm
        `uvm_do_with(item, { alu_ctrl==`ALU_DEFAULT; })

        // ── All I-type opcodes ────────────────────────────────
        `uvm_do_with(item, { alu_ctrl==`ALU_ADDI; })
        `uvm_do_with(item, { alu_ctrl==`ALU_XORI; })
        `uvm_do_with(item, { alu_ctrl==`ALU_ORI;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_ANDI; })
        `uvm_do_with(item, { alu_ctrl==`ALU_SLLI; data_2 inside {[0:31]}; })
        `uvm_do_with(item, { alu_ctrl==`ALU_SRLI; data_2 inside {[0:31]}; })
        `uvm_do_with(item, { alu_ctrl==`ALU_SRAI; data_2 inside {[0:31]}; })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTI;
            data_1==32'hFFFF_FFFE; data_2==32'd1; // true
        })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTI;
            data_1==32'd2; data_2==32'd1;          // false
        })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTIU;
            data_1==32'd0; data_2==32'hFFFF_FFFF; // true
        })
        `uvm_do_with(item, {
            alu_ctrl==`ALU_SLTIU;
            data_1==32'hFFFF_FFFF; data_2==32'd1; // false
        })

        // ── Load/Store opcodes ────────────────────────────────
        `uvm_do_with(item, { alu_ctrl==`ALU_LB;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_LH;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_LW;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_LBU; })
        `uvm_do_with(item, { alu_ctrl==`ALU_LHU; })
        `uvm_do_with(item, { alu_ctrl==`ALU_SB;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_SH;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_SW;  })

        // ── M-extension stubs ─────────────────────────────────
        `uvm_do_with(item, { alu_ctrl==`ALU_MUL;   })
        `uvm_do_with(item, { alu_ctrl==`ALU_DIV;   })
        `uvm_do_with(item, { alu_ctrl==`ALU_REM;   })
        `uvm_do_with(item, { alu_ctrl==`ALU_REMU;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_MULH;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_DIVU;  })
        `uvm_do_with(item, { alu_ctrl==`ALU_MULSU; })
        `uvm_do_with(item, { alu_ctrl==`ALU_MULU;  })
        
       	// LW misaligned (address ends in non-zero low bits)
`uvm_do_with(item, { alu_ctrl==`ALU_LW; (data_1 + data_2) % 4 != 0; })
// LW aligned
`uvm_do_with(item, { alu_ctrl==`ALU_LW; (data_1 + data_2) % 4 == 0; })
// SW misaligned / aligned similarly
`uvm_do_with(item, { alu_ctrl==`ALU_SW; (data_1 + data_2) % 4 != 0; })
`uvm_do_with(item, { alu_ctrl==`ALU_SW; (data_1 + data_2) % 4 == 0; })
    endtask
endclass

`endif // ALUUNIT_SEQ_SV
