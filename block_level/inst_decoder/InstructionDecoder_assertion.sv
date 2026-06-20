`ifndef INSTRUCTIONDECODER_ASSERTION_SV
`define INSTRUCTIONDECODER_ASSERTION_SV

`include "header.vh"

module InstructionDecoder_assertion (
    input wire        clk,
    input wire [31:0] inst_out,
    input wire [6:0]  op_code,
    input wire [2:0]  fn_3,
    input wire [6:0]  fn_7,
    input wire [4:0]  rs_1,
    input wire [4:0]  rs_2,
    input wire [4:0]  rd,
    input wire [31:0] imm,
    input wire [31:0] zimm,
    input wire        csr_imm_sel,
    input wire        illegal_inst,
    input wire        ecall,
    input wire        ebreak,
    input wire        csr_enable,
    input wire        mret
);

    //-------------------------------------------------------------------------
    // A0: Mutual exclusion — only one of {ecall,ebreak,mret,csr_enable,
    //     illegal_inst} active at a time (combinational, checked immediately)
    //-------------------------------------------------------------------------
    property p_oneshot_flags;
        @(posedge clk)
        $onehot0({ecall, ebreak, mret, csr_enable, illegal_inst});
    endproperty
    ASS_ONESHOT: assert property (p_oneshot_flags)
        else $error("ASSERT FAIL: more than one flag active. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A1: R-type — op_code matches, no imm expected (stays 0 for r-type)
    //-------------------------------------------------------------------------
    property p_rtype_opcode;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_RTYPE) |->
            (op_code == `OPCODE_RTYPE) &&
            !illegal_inst && !ecall && !ebreak && !mret && !csr_enable;
    endproperty
    ASS_RTYPE: assert property (p_rtype_opcode)
        else $error("ASSERT FAIL: R-type decode. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A2: I-type ALU — op_code matches
    //-------------------------------------------------------------------------
    property p_itype_opcode;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_ITYPE) |->
            (op_code == `OPCODE_ITYPE) && !illegal_inst;
    endproperty
    ASS_ITYPE: assert property (p_itype_opcode)
        else $error("ASSERT FAIL: I-type decode. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A3: LOAD — op_code matches
    //-------------------------------------------------------------------------
    property p_ltype_opcode;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_LTYPE) |->
            (op_code == `OPCODE_LTYPE) && !illegal_inst;
    endproperty
    ASS_LTYPE: assert property (p_ltype_opcode)
        else $error("ASSERT FAIL: LOAD decode. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A4: STORE — op_code matches
    //-------------------------------------------------------------------------
    property p_stype_opcode;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_STYPE) |->
            (op_code == `OPCODE_STYPE) && !illegal_inst;
    endproperty
    ASS_STYPE: assert property (p_stype_opcode)
        else $error("ASSERT FAIL: STORE decode. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A5: BRANCH — op_code matches, imm[0] always 0
    //-------------------------------------------------------------------------
    property p_btype_opcode;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_BTYPE) |->
            (op_code == `OPCODE_BTYPE) && (imm[0] == 1'b0) && !illegal_inst;
    endproperty
    ASS_BTYPE: assert property (p_btype_opcode)
        else $error("ASSERT FAIL: BRANCH decode. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A6: LUI — op_code, imm[11:0] == 0
    //-------------------------------------------------------------------------
    property p_lui_opcode;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_LUI) |->
            (op_code == `OPCODE_LUI) && (imm[11:0] == 12'b0) && !illegal_inst;
    endproperty
    ASS_LUI: assert property (p_lui_opcode)
        else $error("ASSERT FAIL: LUI decode. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A7: AUIPC — op_code, imm[11:0] == 0
    //-------------------------------------------------------------------------
    property p_auipc_opcode;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_AUIPC) |->
            (op_code == `OPCODE_AUIPC) && (imm[11:0] == 12'b0) && !illegal_inst;
    endproperty
    ASS_AUIPC: assert property (p_auipc_opcode)
        else $error("ASSERT FAIL: AUIPC decode. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A8: JAL — op_code, imm[0] == 0
    //-------------------------------------------------------------------------
    property p_jal_opcode;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_JAL) |->
            (op_code == `OPCODE_JAL) && (imm[0] == 1'b0) && !illegal_inst;
    endproperty
    ASS_JAL: assert property (p_jal_opcode)
        else $error("ASSERT FAIL: JAL decode. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A9: Legal JALR — fn3==000 → op_code=JALR, not illegal
    //-------------------------------------------------------------------------
    property p_jalr_legal;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_JALR && inst_out[14:12] == `FUNCT3_0) |->
            (op_code == `OPCODE_JALR) && !illegal_inst;
    endproperty
    ASS_JALR_LEGAL: assert property (p_jalr_legal)
        else $error("ASSERT FAIL: Legal JALR. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A10: Illegal JALR — fn3!=000 → illegal_inst asserted
    //-------------------------------------------------------------------------
    property p_jalr_illegal;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_JALR && inst_out[14:12] != `FUNCT3_0) |->
            illegal_inst;
    endproperty
    ASS_JALR_ILLEGAL: assert property (p_jalr_illegal)
        else $error("ASSERT FAIL: Illegal JALR should set illegal_inst. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A11: ECALL encoding
    //-------------------------------------------------------------------------
    property p_ecall;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_SYSTEM &&
         inst_out[14:12] == 3'b000 &&
         inst_out[31:20] == 12'b000000000000) |->
            ecall && !ebreak && !mret && !illegal_inst;
    endproperty
    ASS_ECALL: assert property (p_ecall)
        else $error("ASSERT FAIL: ECALL. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A12: EBREAK encoding
    //-------------------------------------------------------------------------
    property p_ebreak;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_SYSTEM &&
         inst_out[14:12] == 3'b000 &&
         inst_out[31:20] == 12'b000000000001) |->
            ebreak && !ecall && !mret && !illegal_inst;
    endproperty
    ASS_EBREAK: assert property (p_ebreak)
        else $error("ASSERT FAIL: EBREAK. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A13: MRET encoding
    //-------------------------------------------------------------------------
    property p_mret;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_SYSTEM &&
         inst_out[14:12] == 3'b000 &&
         inst_out[31:20] == 12'b001100000010) |->
            mret && !ecall && !ebreak && !illegal_inst;
    endproperty
    ASS_MRET: assert property (p_mret)
        else $error("ASSERT FAIL: MRET. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A14: CSR enable — fn3 != 000 in SYSTEM
    //-------------------------------------------------------------------------
    property p_csr_enable;
        @(posedge clk)
        (inst_out[6:0] == `OPCODE_SYSTEM && inst_out[14:12] != 3'b000) |->
            csr_enable && !illegal_inst && !ecall && !ebreak && !mret;
    endproperty
    ASS_CSR_ENABLE: assert property (p_csr_enable)
        else $error("ASSERT FAIL: CSR enable. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A15: CSR immediate select (bit 14 of inst)
    //-------------------------------------------------------------------------
    property p_csr_imm_sel;
        @(posedge clk)
        csr_enable |-> (csr_imm_sel == inst_out[14]);
    endproperty
    ASS_CSR_IMM_SEL: assert property (p_csr_imm_sel)
        else $error("ASSERT FAIL: csr_imm_sel != inst[14]. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A16: zimm is zero-extended uimm[4:0] when CSR active
    //-------------------------------------------------------------------------
    property p_zimm;
        @(posedge clk)
        csr_enable |-> (zimm == {27'b0, inst_out[19:15]});
    endproperty
    ASS_ZIMM: assert property (p_zimm)
        else $error("ASSERT FAIL: zimm mismatch. inst=0x%08h", inst_out);

    //-------------------------------------------------------------------------
    // A17: Unknown opcode → illegal_inst
    //-------------------------------------------------------------------------
    property p_unknown_opcode;
        @(posedge clk)
        !(inst_out[6:0] inside {`OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
                                 `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_LUI,
                                 `OPCODE_AUIPC, `OPCODE_JAL,  `OPCODE_JALR,
                                 `OPCODE_SYSTEM}) |->
            illegal_inst;
    endproperty
    ASS_UNKNOWN_OP: assert property (p_unknown_opcode)
        else $error("ASSERT FAIL: Unknown opcode should set illegal_inst. inst=0x%08h", inst_out);

endmodule : InstructionDecoder_assertion

`endif // INSTRUCTIONDECODER_ASSERTION_SV
