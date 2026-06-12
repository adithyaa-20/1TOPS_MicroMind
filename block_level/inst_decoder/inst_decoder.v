`include "header.vh"

module inst_decoder #(
    parameter OPCODE_W = 7,
    parameter FUN3_W   = 3,
    parameter FUN7_W   = 7,
    parameter REG_W    = 5,
    parameter IMM_W    = 32
)(
    input  wire [IMM_W-1:0]    inst_out,
    input  wire                stall_id,

    output reg  [OPCODE_W-1:0] op_code,
    output reg  [FUN3_W-1:0]   fn_3,
    output reg  [FUN7_W-1:0]   fn_7,
    output reg  [REG_W-1:0]    rs_1,
    output reg  [REG_W-1:0]    rs_2,
    output reg  [REG_W-1:0]    rd,
    output reg  [IMM_W-1:0]    imm,
    output reg                 illegal_inst,
    output reg                 ecall,
    output reg                 ebreak,
    output reg                 csr_enable,
    output reg                 mret
);

always @(*) begin
    // default values
    op_code      = `OPCODE_DEFAULT;
    fn_3         = `FUNCT3_0;
    fn_7         = `FUNCT7_NORMAL;
    rs_1         = 5'b0;
    rs_2         = 5'b0;
    rd           = 5'b0;
    imm          = 32'b0;
    illegal_inst = 1'b0;
    ecall        = 1'b0;
    ebreak       = 1'b0;
    mret         = 1'b0;
    csr_enable   = 1'b0;

    // Stall — inject NOP bubble, hold all outputs at default
    if (stall_id == 1'b1) begin
        op_code      = `OPCODE_DEFAULT;
        fn_3         = `FUNCT3_0;
        fn_7         = `FUNCT7_NORMAL;
        rs_1         = 5'b0;
        rs_2         = 5'b0;
        rd           = 5'b0;
        imm          = 32'b0;
        illegal_inst = 1'b0;
        ecall        = 1'b0;
        ebreak       = 1'b0;
        mret         = 1'b0;
        csr_enable   = 1'b0;
    end

    // R-TYPE
    else if (inst_out[6:0] == `OPCODE_RTYPE) begin
        op_code = `OPCODE_RTYPE;
        fn_3    = inst_out[14:12];
        fn_7    = inst_out[31:25];
        rs_1    = inst_out[19:15];
        rs_2    = inst_out[24:20];
        rd      = inst_out[11:7];
    end

    // I-TYPE ALU
    else if (inst_out[6:0] == `OPCODE_ITYPE) begin
        op_code = `OPCODE_ITYPE;
        fn_3    = inst_out[14:12];
        fn_7    = inst_out[31:25];    // needed for SRLI vs SRAI
        rs_1    = inst_out[19:15];
        rd      = inst_out[11:7];
        imm     = {{20{inst_out[31]}}, inst_out[31:20]};
    end

    // LOAD
    else if (inst_out[6:0] == `OPCODE_LTYPE) begin
        op_code = `OPCODE_LTYPE;
        fn_3    = inst_out[14:12];
        rs_1    = inst_out[19:15];
        rd      = inst_out[11:7];
        imm     = {{20{inst_out[31]}}, inst_out[31:20]};
    end

    // STORE
    else if (inst_out[6:0] == `OPCODE_STYPE) begin
        op_code = `OPCODE_STYPE;
        fn_3    = inst_out[14:12];
        rs_1    = inst_out[19:15];
        rs_2    = inst_out[24:20];
        imm     = {{20{inst_out[31]}}, inst_out[31:25], inst_out[11:7]};
    end

    // BRANCH
    else if (inst_out[6:0] == `OPCODE_BTYPE) begin
        op_code = `OPCODE_BTYPE;
        fn_3    = inst_out[14:12];
        rs_1    = inst_out[19:15];
        rs_2    = inst_out[24:20];
        imm     = {{19{inst_out[31]}}, inst_out[31],
                    inst_out[7], inst_out[30:25],
                    inst_out[11:8], 1'b0};
    end

    // LUI
    else if (inst_out[6:0] == `OPCODE_LUI) begin
        op_code = `OPCODE_LUI;
        rd      = inst_out[11:7];
        imm     = {inst_out[31:12], 12'b0};
    end

    // AUIPC
    else if (inst_out[6:0] == `OPCODE_AUIPC) begin
        op_code = `OPCODE_AUIPC;
        rd      = inst_out[11:7];
        imm     = {inst_out[31:12], 12'b0};
    end

    // JAL
    else if (inst_out[6:0] == `OPCODE_JAL) begin
        op_code = `OPCODE_JAL;
        rd      = inst_out[11:7];
        imm     = {{11{inst_out[31]}}, inst_out[31],
                    inst_out[19:12], inst_out[20],
                    inst_out[30:21], 1'b0};
    end

    // JALR
    else if (inst_out[6:0] == `OPCODE_JALR) begin
        if (fn_3 == `FUNCT3_0) begin
            op_code = `OPCODE_JALR;
            fn_3    = inst_out[14:12];
            rs_1    = inst_out[19:15];
            rd      = inst_out[11:7];
            imm     = {{20{inst_out[31]}}, inst_out[31:20]};
        end
        else begin
            illegal_inst = 1'b1;
        end
    end

    // SYSTEM: ECALL, EBREAK, MRET, CSR*
    else if (inst_out[6:0] == `OPCODE_SYSTEM) begin
        op_code = `OPCODE_SYSTEM;
        fn_3    = inst_out[14:12];
        rs_1    = inst_out[19:15];
        rd      = inst_out[11:7];
        imm     = {20'b0, inst_out[31:20]};    // CSR address — zero extended

        // fn_3 == 000 → privileged instructions
        if (inst_out[14:12] == `FUNCT3_0) begin

            // ECALL
            if (inst_out[31:20] == 12'b000000000000) begin
                ecall = 1'b1;
            end

            // EBREAK
            else if (inst_out[31:20] == 12'b000000000001) begin
                ebreak = 1'b1;
            end

            // MRET
            else if (inst_out[31:20] == 12'b001100000010) begin
                mret = 1'b1;
            end

            // Unknown privileged instruction → illegal
            else begin
                illegal_inst = 1'b1;
            end
        end

        // fn_3 != 000 → CSR instructions
        // (CSRRW, CSRRS, CSRRC, CSRRWI, CSRRSI, CSRRCI)
        else begin
            csr_enable = 1'b1;
        end
    end

    // Unknown opcode → illegal instruction
    else begin
        illegal_inst = 1'b1;
    end

end

endmodule
