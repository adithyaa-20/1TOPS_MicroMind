`ifndef PCSRCCTRLUNIT_SEQ_SV
`define PCSRCCTRLUNIT_SEQ_SV

`include "header.vh"

// ─── Base sequence ───────────────────────────────────────────────
class PcSrcCtrlUnit_base_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_base_seq)

    function new(string name = "PcSrcCtrlUnit_base_seq");
        super.new(name);
    endfunction

    task body();
        PcSrcCtrlUnit_seq_item item;
        repeat (20) begin
            item = PcSrcCtrlUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize())
                `uvm_fatal("RAND", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ─── Trap priority sequence ──────────────────────────────────────
class PcSrcCtrlUnit_trap_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_trap_seq)

    function new(string name = "PcSrcCtrlUnit_trap_seq");
        super.new(name);
    endfunction

    task body();
        PcSrcCtrlUnit_seq_item item;
        repeat (10) begin
            item = PcSrcCtrlUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with { trap_taken == 1'b1; })
                `uvm_fatal("RAND", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ─── MRET sequence ───────────────────────────────────────────────
class PcSrcCtrlUnit_mret_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_mret_seq)

    function new(string name = "PcSrcCtrlUnit_mret_seq");
        super.new(name);
    endfunction

    task body();
        PcSrcCtrlUnit_seq_item item;
        repeat (10) begin
            item = PcSrcCtrlUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                trap_taken        == 1'b0;
                inst_decoder_mret == 1'b1;
            })
                `uvm_fatal("RAND", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ─── Branch taken sequence ───────────────────────────────────────
class PcSrcCtrlUnit_branch_taken_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_branch_taken_seq)

    function new(string name = "PcSrcCtrlUnit_branch_taken_seq");
        super.new(name);
    endfunction

    task body();
        PcSrcCtrlUnit_seq_item item;
        repeat (10) begin
            item = PcSrcCtrlUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                trap_taken        == 1'b0;
                inst_decoder_mret == 1'b0;
                op_code_ie        == `OPCODE_BTYPE;
                branch_taken      == 1'b1;
            })
                `uvm_fatal("RAND", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ─── JAL sequence ────────────────────────────────────────────────
class PcSrcCtrlUnit_jal_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_jal_seq)

    function new(string name = "PcSrcCtrlUnit_jal_seq");
        super.new(name);
    endfunction

    task body();
        PcSrcCtrlUnit_seq_item item;
        repeat (10) begin
            item = PcSrcCtrlUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                trap_taken        == 1'b0;
                inst_decoder_mret == 1'b0;
                op_code_ie        == `OPCODE_JAL;
            })
                `uvm_fatal("RAND", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ─── JALR sequence ───────────────────────────────────────────────
class PcSrcCtrlUnit_jalr_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_jalr_seq)

    function new(string name = "PcSrcCtrlUnit_jalr_seq");
        super.new(name);
    endfunction

    task body();
        PcSrcCtrlUnit_seq_item item;
        repeat (10) begin
            item = PcSrcCtrlUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                trap_taken        == 1'b0;
                inst_decoder_mret == 1'b0;
                op_code_ie        == `OPCODE_JALR;
            })
                `uvm_fatal("RAND", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ─── Default opcode sequence (hits default case) ─────────────────
class PcSrcCtrlUnit_default_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_default_seq)

    function new(string name = "PcSrcCtrlUnit_default_seq");
        super.new(name);
    endfunction

    task body();
        PcSrcCtrlUnit_seq_item item;
        repeat (10) begin
            item = PcSrcCtrlUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                trap_taken        == 1'b0;
                inst_decoder_mret == 1'b0;
                op_code_ie        == 7'b0000000;
            })
                `uvm_fatal("RAND", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// ─── Bit4 toggle sequence (toggles op_code_ie[4]) ────────────────
class PcSrcCtrlUnit_bit4_toggle_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_bit4_toggle_seq)

    function new(string name = "PcSrcCtrlUnit_bit4_toggle_seq");
        super.new(name);
    endfunction

    task body();
        PcSrcCtrlUnit_seq_item item;

        // Drive bit4=1
        item = PcSrcCtrlUnit_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
            trap_taken        == 1'b0;
            inst_decoder_mret == 1'b0;
            op_code_ie        == 7'b0010000;
        })
            `uvm_fatal("RAND", "Randomization failed")
        finish_item(item);

        // Drive bit4=0
        item = PcSrcCtrlUnit_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
            trap_taken        == 1'b0;
            inst_decoder_mret == 1'b0;
            op_code_ie        == 7'b0000000;
        })
            `uvm_fatal("RAND", "Randomization failed")
        finish_item(item);

    endtask
endclass

// ─── Trap toggle sequence (forces pc_src[2] to toggle both ways) ──
class PcSrcCtrlUnit_trap_toggle_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_trap_toggle_seq)

    function new(string name = "PcSrcCtrlUnit_trap_toggle_seq");
        super.new(name);
    endfunction

    task body();
        PcSrcCtrlUnit_seq_item item;

        // Step 1: trap_taken=1 → pc_src = PC_TRAP = 3'b100, bit[2] goes 0→1
        item = PcSrcCtrlUnit_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
            trap_taken        == 1'b1;
            inst_decoder_mret == 1'b0;
            op_code_ie        == `OPCODE_DEFAULT;
            branch_taken      == 1'b0;
        })
            `uvm_fatal("RAND", "Randomization failed")
        finish_item(item);

        // Step 2: trap_taken=0 → pc_src = PC_NEXT_IN = 3'b000, bit[2] goes 1→0
        item = PcSrcCtrlUnit_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
            trap_taken        == 1'b0;
            inst_decoder_mret == 1'b0;
            op_code_ie        == `OPCODE_DEFAULT;
            branch_taken      == 1'b0;
        })
            `uvm_fatal("RAND", "Randomization failed")
        finish_item(item);

    endtask
endclass

// ─── Branch not taken sequence ───────────────────────────────────
class PcSrcCtrlUnit_branch_nottaken_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_branch_nottaken_seq)

    function new(string name = "PcSrcCtrlUnit_branch_nottaken_seq");
        super.new(name);
    endfunction

    task body();
        PcSrcCtrlUnit_seq_item item;
        repeat (5) begin
            item = PcSrcCtrlUnit_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize() with {
                trap_taken        == 1'b0;
                inst_decoder_mret == 1'b0;
                op_code_ie        == `OPCODE_BTYPE;
                branch_taken      == 1'b0;
            })
                `uvm_fatal("RAND", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

// =====================================================================
//  ADDED SEQUENCES (new tests)
// =====================================================================

// ─── Helper base: drives one fully specified item ────────────────
// valid_opcode_c is switched off so ANY 7-bit opcode can be driven.
class PcSrcCtrlUnit_drive_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_drive_seq)

    function new(string name = "PcSrcCtrlUnit_drive_seq");
        super.new(name);
    endfunction

    task drive(logic [6:0] opc, logic bt, logic tr, logic mr);
        PcSrcCtrlUnit_seq_item item;
        item = PcSrcCtrlUnit_seq_item::type_id::create("item");
        start_item(item);
        item.valid_opcode_c.constraint_mode(0);
        if (!item.randomize() with {
            op_code_ie        == opc;
            branch_taken      == bt;
            trap_taken        == tr;
            inst_decoder_mret == mr;
        })
            `uvm_fatal("RAND", "Randomization failed")
        finish_item(item);
    endtask
endclass

// ─── Priority truth-table: trap > mret > opcode (32 items) ───────
class PcSrcCtrlUnit_priority_seq extends PcSrcCtrlUnit_drive_seq;
    `uvm_object_utils(PcSrcCtrlUnit_priority_seq)

    function new(string name = "PcSrcCtrlUnit_priority_seq");
        super.new(name);
    endfunction

    task body();
        logic [6:0] ops [4];
        ops[0] = `OPCODE_BTYPE;
        ops[1] = `OPCODE_JAL;
        ops[2] = `OPCODE_JALR;
        ops[3] = 7'b0000000;
        for (int o = 0; o < 4; o++)
            for (int t = 0; t < 2; t++)
                for (int m = 0; m < 2; m++)
                    for (int b = 0; b < 2; b++)
                        drive(ops[o], b[0], t[0], m[0]);
    endtask
endclass

// ─── Opcode sweep: all 128 opcodes x trap x mret x branch_taken ──
class PcSrcCtrlUnit_opcode_sweep_seq extends PcSrcCtrlUnit_drive_seq;
    `uvm_object_utils(PcSrcCtrlUnit_opcode_sweep_seq)

    function new(string name = "PcSrcCtrlUnit_opcode_sweep_seq");
        super.new(name);
    endfunction

    task body();
        for (int o = 0; o < 128; o++)
            for (int t = 0; t < 2; t++)
                for (int m = 0; m < 2; m++)
                    for (int b = 0; b < 2; b++)
                        drive(o[6:0], b[0], t[0], m[0]);
    endtask
endclass

// ─── Opcode bit-flip: valid opcode, then same opcode with 1 bit flipped
class PcSrcCtrlUnit_bitflip_seq extends PcSrcCtrlUnit_drive_seq;
    `uvm_object_utils(PcSrcCtrlUnit_bitflip_seq)

    function new(string name = "PcSrcCtrlUnit_bitflip_seq");
        super.new(name);
    endfunction

    task body();
        logic [6:0] base [3];
        base[0] = `OPCODE_BTYPE;
        base[1] = `OPCODE_JAL;
        base[2] = `OPCODE_JALR;
        for (int i = 0; i < 3; i++)
            for (int k = 0; k < 7; k++) begin
                drive(base[i], 1'b1, 1'b0, 1'b0);
                drive(base[i] ^ (7'b1 << k), 1'b1, 1'b0, 1'b0);
            end
    endtask
endclass

// ─── Transition: every ordered pair of the 5 pc_src outcomes ─────
class PcSrcCtrlUnit_transition_seq extends PcSrcCtrlUnit_drive_seq;
    `uvm_object_utils(PcSrcCtrlUnit_transition_seq)

    function new(string name = "PcSrcCtrlUnit_transition_seq");
        super.new(name);
    endfunction

    // 0=PC_NEXT_IN 1=PC_TARGET(JAL) 2=JALR_PC 3=TRAP_PC 4=MRET_PC
    task apply(int s);
        case (s)
            0: drive(7'b0000000,    1'b0, 1'b0, 1'b0);
            1: drive(`OPCODE_JAL,   1'b0, 1'b0, 1'b0);
            2: drive(`OPCODE_JALR,  1'b0, 1'b0, 1'b0);
            3: drive(7'b0000000,    1'b0, 1'b1, 1'b0);
            4: drive(7'b0000000,    1'b0, 1'b0, 1'b1);
        endcase
    endtask

    task body();
        for (int a = 0; a < 5; a++)
            for (int b = 0; b < 5; b++) begin
                apply(a);
                apply(b);
            end
    endtask
endclass

// ─── Parameterised random: num_items, optional all-opcode mode ───
class PcSrcCtrlUnit_random_seq extends uvm_sequence #(PcSrcCtrlUnit_seq_item);
    `uvm_object_utils(PcSrcCtrlUnit_random_seq)

    int unsigned num_items = 100;
    bit          wide      = 0;   // 1 = any 7-bit opcode

    function new(string name = "PcSrcCtrlUnit_random_seq");
        super.new(name);
    endfunction

    task body();
        PcSrcCtrlUnit_seq_item item;
        repeat (num_items) begin
            item = PcSrcCtrlUnit_seq_item::type_id::create("item");
            start_item(item);
            if (wide) item.valid_opcode_c.constraint_mode(0);
            if (!item.randomize())
                `uvm_fatal("RAND", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass

`endif
