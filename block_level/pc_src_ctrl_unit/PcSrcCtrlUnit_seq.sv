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

`endif
