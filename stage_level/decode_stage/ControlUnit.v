`include "header.vh"

module ControlUnit #(
    parameter OPCODE_W     = 7,
    parameter FUN3_W       = 3,
    parameter FUN7_W       = 7,
    parameter RESULT_SRC_W = 3,
    parameter ALU_CTRL_W   = 6,
    parameter IMM_SRC_W    = 3
)(
    input  wire [OPCODE_W-1:0] op_code,
    input  wire [FUN3_W-1:0]   fn_3,
    input  wire [FUN7_W-1:0]   fn_7,

    output reg  [OPCODE_W-1:0]     op_code_id,
    output reg  [FUN3_W-1:0]       fn_3_id,
    output reg  [RESULT_SRC_W-1:0] result_src,
    output reg                     mem_wr,
    output reg                     mem_r,
    output reg  [ALU_CTRL_W-1:0]   alu_ctrl,
    output reg                     alu_src,
    output reg                     reg_wr,
    output reg                     use_rs1,
    output reg                     use_rs2,
    output reg  [IMM_SRC_W-1:0]    imm_src
);

always @(*) begin
    // default values
    mem_wr     = 1'b0;
    mem_r      = 1'b0;
    alu_src    = 1'b0;
    reg_wr     = 1'b0;
    imm_src    = `IMM_ITYPE;
    alu_ctrl   = `ALU_DEFAULT;
    result_src = `RESULT_ALU;
    use_rs1    = 1'b0;
    use_rs2    = 1'b0;
    op_code_id = `OPCODE_DEFAULT;
    fn_3_id    = `FUNCT3_0;

    // R-TYPE
    if (op_code == `OPCODE_RTYPE) begin
        reg_wr     = 1'b1;
        alu_src    = 1'b0;
        use_rs1    = 1'b1;
        use_rs2    = 1'b1;
        op_code_id = op_code;
        fn_3_id    = fn_3;

        case (fn_3)
            `FUNCT3_0: begin
                if (fn_7 == `FUNCT7_NORMAL) begin
                    alu_ctrl   = `ALU_ADD;
                    result_src = `RESULT_ALU;
                end
                else if (fn_7 == `FUNCT7_MEXT) begin
                    alu_ctrl   = `ALU_MUL;
                    result_src = `RESULT_MD;
                end
                else if (fn_7 == `FUNCT7_ALT) begin
                    alu_ctrl   = `ALU_SUB;
                    result_src = `RESULT_ALU;
                end
                else begin
                        result_src = `RESULT_ALU;
                        alu_ctrl = `ALU_DEFAULT;
                end
            end

            `FUNCT3_1: begin
                if (fn_7 == `FUNCT7_NORMAL) begin
                    alu_ctrl   = `ALU_SLL;
                    result_src = `RESULT_ALU;
                end
                else if (fn_7 == `FUNCT7_MEXT) begin
                    alu_ctrl   = `ALU_MULH;
                    result_src = `RESULT_MD;
                end
                else begin
                        result_src = `RESULT_ALU;
                        alu_ctrl = `ALU_DEFAULT;
                end
            end

            `FUNCT3_2: begin
                if (fn_7 == `FUNCT7_NORMAL) begin
                    alu_ctrl   = `ALU_SLT;
                    result_src = `RESULT_ALU;
                end
                else if (fn_7 == `FUNCT7_MEXT) begin
                    alu_ctrl   = `ALU_MULSU;
                    result_src = `RESULT_MD;
                end
                else begin
                        result_src = `RESULT_ALU;
                        alu_ctrl = `ALU_DEFAULT;
                end
            end

            `FUNCT3_3: begin
                if (fn_7 == `FUNCT7_NORMAL) begin
                    alu_ctrl   = `ALU_SLTU;
                    result_src = `RESULT_ALU;
                end
                else if (fn_7 == `FUNCT7_MEXT) begin
                    alu_ctrl   = `ALU_MULU;
                    result_src = `RESULT_MD;
                end
                else begin
                        result_src = `RESULT_ALU;
                        alu_ctrl = `ALU_DEFAULT;
                end
            end

            `FUNCT3_4: begin
                if (fn_7 == `FUNCT7_NORMAL) begin
                    alu_ctrl   = `ALU_XOR;
                    result_src = `RESULT_ALU;
                end
                else if (fn_7 == `FUNCT7_MEXT) begin
                    alu_ctrl   = `ALU_DIV;
                    result_src = `RESULT_MD;
                end
                else begin
                        result_src = `RESULT_ALU;
                        alu_ctrl = `ALU_DEFAULT;
                end
            end

            `FUNCT3_5: begin
                if (fn_7 == `FUNCT7_NORMAL) begin
                    alu_ctrl   = `ALU_SRL;
                    result_src = `RESULT_ALU;
                end
                else if (fn_7 == `FUNCT7_MEXT) begin
                    alu_ctrl   = `ALU_DIVU;
                    result_src = `RESULT_MD;
                end
                else if (fn_7 == `FUNCT7_ALT) begin
                    alu_ctrl   = `ALU_SRA;
                    result_src = `RESULT_ALU;
                end
                else begin
                        result_src = `RESULT_ALU;
                        alu_ctrl = `ALU_DEFAULT;
                end
            end

            `FUNCT3_6: begin
                if (fn_7 == `FUNCT7_NORMAL) begin
                    alu_ctrl   = `ALU_OR;
                    result_src = `RESULT_ALU;
                end
                else if (fn_7 == `FUNCT7_MEXT) begin
                    alu_ctrl   = `ALU_REM;
                    result_src = `RESULT_MD;
                end
                else begin
                        result_src = `RESULT_ALU;
                        alu_ctrl = `ALU_DEFAULT;
                end
            end

            `FUNCT3_7: begin
                if (fn_7 == `FUNCT7_NORMAL) begin
                    alu_ctrl   = `ALU_AND;
                    result_src = `RESULT_ALU;
                end
                else if (fn_7 == `FUNCT7_MEXT) begin
                    alu_ctrl   = `ALU_REMU;
                    result_src = `RESULT_MD;
                end
                else begin
                        result_src = `RESULT_ALU;
                        alu_ctrl = `ALU_DEFAULT;
                end
            end

       /*     default: begin
                alu_ctrl   = `ALU_DEFAULT;
                result_src = `RESULT_ALU;
            end*/
        endcase
    end

    // I-TYPE
    else if (op_code == `OPCODE_ITYPE) begin
        reg_wr     = 1'b1;
        alu_src    = 1'b1;
        use_rs1    = 1'b1;
        imm_src    = `IMM_ITYPE;
        result_src = `RESULT_ALU;
        op_code_id = op_code;
        fn_3_id    = fn_3;

        case (fn_3)
            `FUNCT3_0: alu_ctrl = `ALU_ADDI;
            `FUNCT3_1: alu_ctrl = `ALU_SLLI;
            `FUNCT3_2: alu_ctrl = `ALU_SLTI;
            `FUNCT3_3: alu_ctrl = `ALU_SLTIU;
            `FUNCT3_4: alu_ctrl = `ALU_XORI;
            `FUNCT3_5: begin
                if (fn_7 == `FUNCT7_NORMAL)
                    alu_ctrl = `ALU_SRLI;
                else if (fn_7 == `FUNCT7_ALT)
                    alu_ctrl = `ALU_SRAI;
                else
                    alu_ctrl = `ALU_DEFAULT;
            end
            `FUNCT3_6: alu_ctrl = `ALU_ORI;
            `FUNCT3_7: alu_ctrl = `ALU_ANDI;
     //       default:   alu_ctrl = `ALU_DEFAULT;
        endcase
    end

    // LOAD
    else if (op_code == `OPCODE_LTYPE) begin
        reg_wr     = 1'b1;
        mem_r      = 1'b1;
        alu_src    = 1'b1;
        use_rs1    = 1'b1;
        imm_src    = `IMM_ITYPE;
        result_src = `RESULT_MEM;
        op_code_id = op_code;
        fn_3_id    = fn_3;

        case (fn_3)
            `FUNCT3_0: alu_ctrl = `ALU_LB;
            `FUNCT3_1: alu_ctrl = `ALU_LH;
            `FUNCT3_2: alu_ctrl = `ALU_LW;
            `FUNCT3_4: alu_ctrl = `ALU_LBU;
            `FUNCT3_5: alu_ctrl = `ALU_LHU;
            default:   alu_ctrl = `ALU_DEFAULT;
        endcase
    end

    // STORE
    else if (op_code == `OPCODE_STYPE) begin
        mem_wr     = 1'b1;
        alu_src    = 1'b1;
        use_rs1    = 1'b1;
        use_rs2    = 1'b1;
        imm_src    = `IMM_STYPE;
        op_code_id = op_code;
        fn_3_id    = fn_3;

        case (fn_3)
            `FUNCT3_0: alu_ctrl = `ALU_SB;
            `FUNCT3_1: alu_ctrl = `ALU_SH;
            `FUNCT3_2: alu_ctrl = `ALU_SW;
            default:   alu_ctrl = `ALU_DEFAULT;
        endcase
    end

    // BRANCH
    else if (op_code == `OPCODE_BTYPE) begin
        alu_src    = 1'b0;
        use_rs1    = 1'b1;
        use_rs2    = 1'b1;
        imm_src    = `IMM_BTYPE;
        op_code_id = op_code;
        fn_3_id    = fn_3;

        case (fn_3)
            `FUNCT3_0: alu_ctrl = `ALU_BEQ;
            `FUNCT3_1: alu_ctrl = `ALU_BNE;
            `FUNCT3_4: alu_ctrl = `ALU_BLT;
            `FUNCT3_5: alu_ctrl = `ALU_BGE;
            `FUNCT3_6: alu_ctrl = `ALU_BLTU;
            `FUNCT3_7: alu_ctrl = `ALU_BGEU;
            default:   alu_ctrl = `ALU_DEFAULT;
        endcase
    end

    // LUI
    else if (op_code == `OPCODE_LUI) begin
        reg_wr     = 1'b1;
        imm_src    = `IMM_LUI;
        result_src = `RESULT_IMM_EX;
        op_code_id = op_code;
    end

    // AUIPC
    else if (op_code == `OPCODE_AUIPC) begin
        reg_wr     = 1'b1;
        imm_src    = `IMM_AUIPC;
        result_src = `RESULT_TARGET;
        op_code_id = op_code;
    end

    // JAL
    else if (op_code == `OPCODE_JAL) begin
        reg_wr     = 1'b1;
        imm_src    = `IMM_JAL;
        result_src = `RESULT_NEXT_ADDR;
        op_code_id = op_code;
    end

    // JALR
    else if (op_code == `OPCODE_JALR) begin
        if (fn_3 == `FUNCT3_0) begin
            reg_wr     = 1'b1;
            alu_src    = 1'b1;
            use_rs1    = 1'b1;
            imm_src    = `IMM_JALR;
            result_src = `RESULT_NEXT_ADDR;
            op_code_id = op_code;
            fn_3_id    = fn_3;
            alu_ctrl   = `ALU_JALR;
        end
        else begin
            result_src = `RESULT_ALU;
            alu_ctrl   = `ALU_DEFAULT;
        end
    end

    // SYSTEM (CSR instructions, ecall/ebreak/mret)
    // FIX: this must be a top-level sibling of OPCODE_JALR, not nested
    // inside it. It was previously written as an "else if" chained off
    // the OPCODE_JALR branch, which made it unreachable dead code --
    // op_code can't simultaneously equal OPCODE_JALR and OPCODE_SYSTEM.
    // Every SYSTEM instruction (ecall/ebreak/mret/csrrw/csrrs/csrrc/...)
    // was therefore falling through to the function defaults
    // (op_code_id = OPCODE_DEFAULT, reg_wr = 0, result_src = RESULT_ALU),
    // so CSR reads/writes never actually happened -- e.g. mepc/mtvec
    // updates in the trap handler silently failed, causing the core to
    // re-fault on the same PC forever after a trap.
    else if (op_code == `OPCODE_SYSTEM) begin
        op_code_id = op_code;
        fn_3_id    = fn_3;

        // CSRRW / CSRRS / CSRRC (register-source form)
        if (fn_3 == `FUNCT3_1 || fn_3 == `FUNCT3_2 || fn_3 == `FUNCT3_3) begin
            reg_wr     = 1'b1;
            use_rs1    = 1'b1;
            result_src = `RESULT_CSR;
        end

        // CSRRWI / CSRRSI / CSRRCI (immediate/zimm form)
        else if (fn_3 == `FUNCT3_5 || fn_3 == `FUNCT3_6 || fn_3 == `FUNCT3_7) begin
            reg_wr     = 1'b1;
            use_rs1    = 1'b0;   // source is zimm, not a register -- must NOT trigger
                                 // hazard-unit RAW/load-use stalls against rs1's field
            result_src = `RESULT_CSR;
        end

        // fn_3 == FUNCT3_0: ecall / ebreak / mret -- no register destination,
        // trap/mret handled entirely via TrapHandler/CsrUnit side channels
        else begin
            reg_wr     = 1'b0;
            result_src = `RESULT_ALU;   // don't-care, no writeback occurs
        end
    end

    // FENCE
    else if (op_code == `OPCODE_FENCE) begin
        op_code_id = op_code;
        fn_3_id    = fn_3;
    end
end

endmodule
