`ifndef INSTRUCTIONDECODER_SEQ_ITEM_SV
`define INSTRUCTIONDECODER_SEQ_ITEM_SV

`include "header.vh"

class InstructionDecoder_seq_item extends uvm_sequence_item;
    `uvm_object_utils(InstructionDecoder_seq_item)

    //-------------------------------------------------------------------------
    // Stimulus field
    //-------------------------------------------------------------------------
    rand logic [31:0] inst_out;

    //-------------------------------------------------------------------------
    // Response fields (captured by monitor)
    //-------------------------------------------------------------------------
    logic [6:0]  op_code;
    logic [2:0]  fn_3;
    logic [6:0]  fn_7;
    logic [4:0]  rs_1;
    logic [4:0]  rs_2;
    logic [4:0]  rd;
    logic [31:0] imm;
    logic [31:0] zimm;
    logic        csr_imm_sel;
    logic        illegal_inst;
    logic        ecall;
    logic        ebreak;
    logic        csr_enable;
    logic        mret;

    //-------------------------------------------------------------------------
    // Opcode shortcuts (derived from inst_out[6:0])
    //-------------------------------------------------------------------------
    // R-type
    constraint c_rtype {
        inst_out[6:0] == `OPCODE_RTYPE -> (
            // fn7 may be NORMAL, ALT (SUB/SRA), or M-extension
            inst_out[31:25] inside {`FUNCT7_NORMAL, `FUNCT7_ALT, 7'b0000001}
        );
    }

    // JALR must have fn3==0 to be legal
    constraint c_jalr_legal {
        // soft: most JALR stimuli should be legal
        soft inst_out[6:0] == `OPCODE_JALR -> inst_out[14:12] == `FUNCT3_0;
    }

    // SYSTEM fn3==000 sub-encodings
    constraint c_system_priv {
        soft inst_out[6:0] == `OPCODE_SYSTEM ->
            inst_out[14:12] inside {3'b000, 3'b001, 3'b010, 3'b011,
                                    3'b100, 3'b101, 3'b110, 3'b111};
    }

    //-------------------------------------------------------------------------
    // Constructor
    //-------------------------------------------------------------------------
    function new(string name = "InstructionDecoder_seq_item");
        super.new(name);
    endfunction

    //-------------------------------------------------------------------------
    // do_copy
    //-------------------------------------------------------------------------
    function void do_copy(uvm_object rhs);
        InstructionDecoder_seq_item rhs_;
        if (!$cast(rhs_, rhs))
            `uvm_fatal("SEQ_ITEM", "Cast failed in do_copy")
        super.do_copy(rhs);
        inst_out     = rhs_.inst_out;
        op_code      = rhs_.op_code;
        fn_3         = rhs_.fn_3;
        fn_7         = rhs_.fn_7;
        rs_1         = rhs_.rs_1;
        rs_2         = rhs_.rs_2;
        rd           = rhs_.rd;
        imm          = rhs_.imm;
        zimm         = rhs_.zimm;
        csr_imm_sel  = rhs_.csr_imm_sel;
        illegal_inst = rhs_.illegal_inst;
        ecall        = rhs_.ecall;
        ebreak       = rhs_.ebreak;
        csr_enable   = rhs_.csr_enable;
        mret         = rhs_.mret;
    endfunction

    //-------------------------------------------------------------------------
    // convert2string
    //-------------------------------------------------------------------------
    function string convert2string();
        return {$sformatf(
            "inst=0x%08h op=%07b fn3=%03b fn7=%07b rs1=%0d rs2=%0d rd=%0d " ,
            inst_out, op_code, fn_3, fn_7, rs_1, rs_2, rd                   ),
            $sformatf(
            "imm=0x%08h zimm=0x%08h csr_imm=%0b ill=%0b ecall=%0b " ,
            imm, zimm, csr_imm_sel, illegal_inst, ecall                      ),
            $sformatf(
            "ebreak=%0b csr_en=%0b mret=%0b",
            ebreak, csr_enable, mret                                          )};
    endfunction

endclass : InstructionDecoder_seq_item

`endif // INSTRUCTIONDECODER_SEQ_ITEM_SV
