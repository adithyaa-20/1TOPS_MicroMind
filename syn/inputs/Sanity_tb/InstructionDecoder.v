`include "header.vh"

module InstructionDecoder #(
    parameter INST_WIDTH   = 32,
    parameter OPCODE_WIDTH = 7,
    parameter FUNCT3_WIDTH = 3,
    parameter FUNCT7_WIDTH = 7,
    parameter REG_ADDR_W   = 5,
    parameter IMM_WIDTH    = 32,
    parameter CSR_ADDR_W   = 12
)(
    input  wire [INST_WIDTH-1:0] inst_out,

    output reg  [OPCODE_WIDTH-1:0] op_code,
    output reg  [FUNCT3_WIDTH-1:0] fn_3,
    output reg  [FUNCT7_WIDTH-1:0] fn_7,

    output reg  [REG_ADDR_W-1:0] rs_1,
    output reg  [REG_ADDR_W-1:0] rs_2,
    output reg  [REG_ADDR_W-1:0] rd,

    output reg  [IMM_WIDTH-1:7] imm,
    output reg  [REG_ADDR_W-1:0] zimm,

    output reg csr_imm_sel,
    output reg illegal_inst,
    output reg ecall,
    output reg ebreak,
    output reg csr_enable,
    output reg mret
);

always @(*) begin

    //----------------------------------------------------------
    // Defaults
    //----------------------------------------------------------
    op_code      = `OPCODE_DEFAULT;
    fn_3         = `FUNCT3_0;
    fn_7         = `FUNCT7_NORMAL;

    rs_1         = {REG_ADDR_W{1'b0}};
    rs_2         = {REG_ADDR_W{1'b0}};
    rd           = {REG_ADDR_W{1'b0}};

    imm          = {(IMM_WIDTH-7){1'b0}};
    zimm         = {REG_ADDR_W{1'b0}};

    csr_imm_sel  = 1'b0;
    illegal_inst = 1'b0;
    ecall        = 1'b0;
    ebreak       = 1'b0;
    csr_enable   = 1'b0;
    mret         = 1'b0;

    //----------------------------------------------------------
    // R-Type
    //----------------------------------------------------------
    if (inst_out[6:0] == `OPCODE_RTYPE) begin

        op_code = inst_out[6:0];
        fn_3    = inst_out[14:12];
        fn_7    = inst_out[31:25];

        rs_1    = inst_out[19:15];
        rs_2    = inst_out[24:20];
        rd      = inst_out[11:7];

    end

    //----------------------------------------------------------
    // I-Type ALU
    //----------------------------------------------------------
    else if (inst_out[6:0] == `OPCODE_ITYPE) begin

        op_code = inst_out[6:0];
        fn_3    = inst_out[14:12];
        fn_7    = inst_out[31:25];

        rs_1    = inst_out[19:15];
        rd      = inst_out[11:7];

        imm     = inst_out[31:7];

    end

    //----------------------------------------------------------
    // Load
    //----------------------------------------------------------
    else if (inst_out[6:0] == `OPCODE_LTYPE) begin

        op_code = inst_out[6:0];
        fn_3    = inst_out[14:12];

        rs_1    = inst_out[19:15];
        rd      = inst_out[11:7];

        imm     = inst_out[31:7];

    end

    //----------------------------------------------------------
    // JALR
    //----------------------------------------------------------
    else if (inst_out[6:0] == `OPCODE_JALR) begin

        fn_3 = inst_out[14:12];

        if(fn_3 == `FUNCT3_0) begin

            op_code = inst_out[6:0];

            rs_1 = inst_out[19:15];
            rd   = inst_out[11:7];

            imm  = inst_out[31:7];

        end
        else
            illegal_inst = 1'b1;

    end

    //----------------------------------------------------------
    // Store
    //----------------------------------------------------------
    else if (inst_out[6:0] == `OPCODE_STYPE) begin

        op_code = inst_out[6:0];
        fn_3    = inst_out[14:12];

        rs_1    = inst_out[19:15];
        rs_2    = inst_out[24:20];

        imm     = inst_out[31:7];

    end

    //----------------------------------------------------------
    // Branch
    //----------------------------------------------------------
    else if (inst_out[6:0] == `OPCODE_BTYPE) begin

        op_code = inst_out[6:0];
        fn_3    = inst_out[14:12];

        rs_1    = inst_out[19:15];
        rs_2    = inst_out[24:20];

        imm = inst_out[31:7];

    end

    //----------------------------------------------------------
    // LUI
    //----------------------------------------------------------
    else if (inst_out[6:0] == `OPCODE_LUI) begin

        op_code = inst_out[6:0];
        rd      = inst_out[11:7];
        imm     = inst_out[31:7];

    end

    //----------------------------------------------------------
    // AUIPC
    //----------------------------------------------------------
    else if (inst_out[6:0] == `OPCODE_AUIPC) begin

        op_code = inst_out[6:0];
        rd      = inst_out[11:7];
        imm     = inst_out[31:7];

    end

    //----------------------------------------------------------
    // JAL
    //----------------------------------------------------------
    else if (inst_out[6:0] == `OPCODE_JAL) begin

        op_code = inst_out[6:0];
        rd      = inst_out[11:7];

        imm = inst_out[31:7];

    end

    //----------------------------------------------------------
    // SYSTEM
    //----------------------------------------------------------
    else if (inst_out[6:0] == `OPCODE_SYSTEM) begin

        fn_3 = inst_out[14:12];
        rd   = inst_out[11:7];

        if(fn_3 == `FUNCT3_0) begin

            // ecall / ebreak / mret: op_code intentionally left at
            // default so ControlUnit behavior for these is unchanged.
            if(inst_out[31:20]==12'h000)
                ecall = 1'b1;
            else if(inst_out[31:20]==12'h001)
                ebreak = 1'b1;
            else if(inst_out[31:20]==12'h302)
                mret = 1'b1;

        end

        else if(fn_3==`FUNCT3_1 ||
                fn_3==`FUNCT3_2 ||
                fn_3==`FUNCT3_3) begin

            // FIX: CSR register forms must report OPCODE_SYSTEM so
            // ControlUnit's op_code == OPCODE_SYSTEM branch runs and
            // reg_wr / use_rs1 are generated.
            op_code     = inst_out[6:0];

            rs_1        = inst_out[19:15];
            csr_enable  = 1'b1;
            csr_imm_sel = 1'b0;

        end

        else if(fn_3==`FUNCT3_5 ||
                fn_3==`FUNCT3_6 ||
                fn_3==`FUNCT3_7) begin

            // FIX: same for CSR immediate forms (csrrwi/csrrsi/csrrci).
            op_code     = inst_out[6:0];

            zimm        = inst_out[19:15];
            csr_enable  = 1'b1;
            csr_imm_sel = 1'b1;

        end

        else
            illegal_inst = 1'b1;

    end

    //----------------------------------------------------------
    // FENCE / FENCE.I  (MISC-MEM, opcode 0x0F)
    // Architectural NOP: in-order, single-issue, no data cache /
    // no out-of-order memory system, so there is nothing to
    // actually fence. Decode it as a recognized, legal, inert
    // instruction rather than letting it fall into illegal_inst.
    //----------------------------------------------------------
    else if (inst_out[6:0] == `OPCODE_FENCE) begin

        op_code = inst_out[6:0];
        fn_3    = inst_out[14:12];   // 000 = FENCE, 001 = FENCE.I
        // rs_1, rs_2, rd, imm intentionally left at their zero
        // defaults above — FENCE's rd/rs1/imm fields encode
        // predecessor/successor ordering bits in real hardware,
        // but this pipeline has no reordering for them to control.

    end

    //----------------------------------------------------------
    // Illegal Instruction
    //----------------------------------------------------------
    else begin
        illegal_inst = 1'b1;
    end

end

endmodule
