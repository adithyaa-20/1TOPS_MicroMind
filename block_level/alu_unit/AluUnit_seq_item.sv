`ifndef ALUUNIT_SEQ_ITEM_SV
`define ALUUNIT_SEQ_ITEM_SV

class AluUnit_seq_item extends uvm_sequence_item;
    `uvm_object_utils(AluUnit_seq_item)

    // ─── Stimulus fields ────────────────────────────────────────────────────
    rand logic [31:0] data_1;
    rand logic [31:0] data_2;
    rand logic [5:0]  alu_ctrl;

    // ─── Response fields ─────────────────────────────────────────────────────
    logic [31:0] alu_result;
    logic        branch_taken;
    logic        misalign_load;
    logic        misalign_store;

    // ─── ALU ctrl encoding (matches header.vh exactly) ───────────────────────
    localparam ALU_DEFAULT = 6'd0;
    // R-TYPE
    localparam ALU_ADD  = 6'd1;
    localparam ALU_SUB  = 6'd2;
    localparam ALU_XOR  = 6'd3;
    localparam ALU_OR   = 6'd4;
    localparam ALU_AND  = 6'd5;
    localparam ALU_SLL  = 6'd6;
    localparam ALU_SRL  = 6'd7;
    localparam ALU_SRA  = 6'd8;
    localparam ALU_SLT  = 6'd9;
    localparam ALU_SLTU = 6'd10;
    // I-TYPE
    localparam ALU_ADDI  = 6'd11;
    localparam ALU_XORI  = 6'd12;
    localparam ALU_ORI   = 6'd13;
    localparam ALU_ANDI  = 6'd14;
    localparam ALU_SLLI  = 6'd15;
    localparam ALU_SRLI  = 6'd16;
    localparam ALU_SRAI  = 6'd17;
    localparam ALU_SLTI  = 6'd18;
    localparam ALU_SLTIU = 6'd19;
    // LOAD
    localparam ALU_LB  = 6'd20;
    localparam ALU_LH  = 6'd21;
    localparam ALU_LW  = 6'd22;
    localparam ALU_LBU = 6'd23;
    localparam ALU_LHU = 6'd24;
    // STORE
    localparam ALU_SB = 6'd25;
    localparam ALU_SH = 6'd26;
    localparam ALU_SW = 6'd27;
    // BRANCH
    localparam ALU_BEQ  = 6'd28;
    localparam ALU_BNE  = 6'd29;
    localparam ALU_BLT  = 6'd30;
    localparam ALU_BGE  = 6'd31;
    localparam ALU_BLTU = 6'd32;
    localparam ALU_BGEU = 6'd33;
    // JUMP
    localparam ALU_JALR = 6'd34;
    // M-EXTENSION
    localparam ALU_MUL   = 6'd35;
    localparam ALU_DIV   = 6'd36;
    localparam ALU_REM   = 6'd37;
    localparam ALU_REMU  = 6'd38;
    localparam ALU_MULH  = 6'd39;
    localparam ALU_DIVU  = 6'd40;
    localparam ALU_MULSU = 6'd41;
    localparam ALU_MULU  = 6'd42;

    // ─── Constraints ─────────────────────────────────────────────────────────
    constraint c_valid_ctrl {
        alu_ctrl inside {[6'd0:6'd42]};
    }

    constraint c_no_div_zero {
        (alu_ctrl == ALU_DIV  ||
         alu_ctrl == ALU_DIVU ||
         alu_ctrl == ALU_REM  ||
         alu_ctrl == ALU_REMU) -> (data_2 != 32'd0);
    }

    // ─── Constructor ─────────────────────────────────────────────────────────
    function new(string name = "AluUnit_seq_item");
        super.new(name);
    endfunction

    // ─── Utilities ───────────────────────────────────────────────────────────
    function string convert2string();
        return $sformatf(
            "alu_ctrl=%0d data_1=0x%08h data_2=0x%08h | alu_result=0x%08h branch_taken=%0b misalign_load=%0b misalign_store=%0b",
            alu_ctrl, data_1, data_2, alu_result, branch_taken, misalign_load, misalign_store
        );
    endfunction

    function void do_copy(uvm_object rhs);
        AluUnit_seq_item rhs_;
        if (!$cast(rhs_, rhs))
            `uvm_fatal("SEQ_ITEM", "do_copy: cast failed")
        super.do_copy(rhs);
        data_1         = rhs_.data_1;
        data_2         = rhs_.data_2;
        alu_ctrl       = rhs_.alu_ctrl;
        alu_result     = rhs_.alu_result;
        branch_taken   = rhs_.branch_taken;
        misalign_load  = rhs_.misalign_load;
        misalign_store = rhs_.misalign_store;
    endfunction

    function bit do_compare(uvm_object rhs, uvm_comparer comparer);
        AluUnit_seq_item rhs_;
        if (!$cast(rhs_, rhs)) return 0;
        return (super.do_compare(rhs, comparer)         &&
                (alu_result     === rhs_.alu_result)    &&
                (branch_taken   === rhs_.branch_taken)  &&
                (misalign_load  === rhs_.misalign_load) &&
                (misalign_store === rhs_.misalign_store));
    endfunction

endclass

`endif // ALUUNIT_SEQ_ITEM_SV
