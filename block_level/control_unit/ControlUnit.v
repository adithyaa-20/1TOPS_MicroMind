//===================================================================================================
//Algorithm 
//===================================================================================================

/*STEP 1: Set everything to safe default values
        ----------------------------------------
        mem_wr   = 0   (don't write memory)
        mem_r    = 0   (don't read memory)
        alu_src  = 0   (use register value)
        reg_wr   = 0   (don't write register)
        use_rs1  = 0   (not using source reg 1)
        use_rs2  = 0   (not using source reg 2)
        imm_src  = I-TYPE
        result   = ALU output
        alu_ctrl = DEFAULT


STEP 2: Look at the opcode and identify instruction type
        ----------------------------------------
        What kind of instruction is this?


        CASE: R-TYPE  (ADD, SUB, AND, OR, MUL...)
        ----------------------------------------
        Enable : reg_wr, use_rs1, use_rs2
        Source : use register (alu_src = 0)
        Then check fn3 + fn7 to find exact operation:

              fn3=0, fn7=NORMAL  -->  ADD
              fn3=0, fn7=ALT     -->  SUB
              fn3=0, fn7=MEXT    -->  MUL  (result from MD unit)

              fn3=1, fn7=NORMAL  -->  SLL  (shift left)
              fn3=1, fn7=MEXT    -->  MULH

              fn3=2, fn7=NORMAL  -->  SLT  (signed less than)
              fn3=2, fn7=MEXT    -->  MULSU

              fn3=3, fn7=NORMAL  -->  SLTU (unsigned less than)
              fn3=3, fn7=MEXT    -->  MULU

              fn3=4, fn7=NORMAL  -->  XOR
              fn3=4, fn7=MEXT    -->  DIV  (result from MD unit)

              fn3=5, fn7=NORMAL  -->  SRL  (shift right logical)
              fn3=5, fn7=ALT     -->  SRA  (shift right arithmetic)
              fn3=5, fn7=MEXT    -->  DIVU

              fn3=6, fn7=NORMAL  -->  OR
              fn3=6, fn7=MEXT    -->  REM

              fn3=7, fn7=NORMAL  -->  AND
              fn3=7, fn7=MEXT    -->  REMU


        CASE: I-TYPE  (ADDI, XORI, ANDI, ORI...)
        ----------------------------------------
        Enable : reg_wr, use_rs1
        Source : use immediate (alu_src = 1)
        Result : from ALU
        Then check fn3 to find exact operation:

              fn3=0  -->  ADDI
              fn3=1  -->  SLLI
              fn3=2  -->  SLTI
              fn3=3  -->  SLTIU
              fn3=4  -->  XORI
              fn3=5  -->  SRLI (fn7=NORMAL)  or  SRAI (fn7=ALT)
              fn3=6  -->  ORI
              fn3=7  -->  ANDI


        CASE: LOAD  (LW, LH, LB...)
        ----------------------------------------
        Enable : reg_wr, mem_r, use_rs1
        Source : use immediate (alu_src = 1)
        Result : from MEMORY
        Then check fn3 to find load size:

              fn3=0  -->  LB  (load byte signed)
              fn3=1  -->  LH  (load half signed)
              fn3=2  -->  LW  (load word)
              fn3=4  -->  LBU (load byte unsigned)
              fn3=5  -->  LHU (load half unsigned)


        CASE: STORE  (SW, SH, SB...)
        ----------------------------------------
        Enable : mem_wr, use_rs1, use_rs2
        Source : use immediate (alu_src = 1)
        No register write (just writing to memory)
        Then check fn3 to find store size:

              fn3=0  -->  SB  (store byte)
              fn3=1  -->  SH  (store half)
              fn3=2  -->  SW  (store word)


        CASE: BRANCH  (BEQ, BNE, BLT, BGE...)
        ----------------------------------------
        Enable : use_rs1, use_rs2
        Source : use register (alu_src = 0)
        No register write (just comparing)
        Then check fn3 to find branch condition:

              fn3=0  -->  BEQ  (branch if equal)
              fn3=1  -->  BNE  (branch if not equal)
              fn3=4  -->  BLT  (branch if less than)
              fn3=5  -->  BGE  (branch if greater or equal)
              fn3=6  -->  BLTU (unsigned less than)
              fn3=7  -->  BGEU (unsigned greater or equal)


        CASE: LUI  (Load Upper Immediate)
        ----------------------------------------
        Enable : reg_wr
        Result : immediate value directly (no ALU needed)
        No registers used


        CASE: AUIPC  (Add Upper Immediate to PC)
        ----------------------------------------
        Enable : reg_wr
        Result : PC + immediate (TARGET)
        No registers used


        CASE: JAL  (Jump and Link)
        ----------------------------------------
        Enable : reg_wr
        Result : save next PC address (return address)
        No registers used


        CASE: JALR  (Jump and Link Register)
        ----------------------------------------
        Check fn3 == 0 first
              YES:
                Enable : reg_wr, use_rs1
                Source : use immediate (alu_src = 1)
                Result : save next PC address
                ALU op : JALR
              NO:
                Default (invalid encoding)


STEP 3: Output all control signals
        ----------------------------------------
        All signals are now set correctly
        Pipeline registers will carry them forward


DONE 

//===================================================================================================
//Instruction Type Summary Table
//===================================================================================================

+----------+---------+--------+--------+---------+---------+----------+----------+
|   Type   | reg_wr  | mem_r  | mem_wr | alu_src | use_rs1 | use_rs2  | result   |
+----------+---------+--------+--------+---------+---------+----------+----------+
| R-TYPE   |   YES   |   NO   |   NO   |  REG    |   YES   |   YES    | ALU / MD |
| I-TYPE   |   YES   |   NO   |   NO   |  IMM    |   YES   |   NO     | ALU      |
| LOAD     |   YES   |  YES   |   NO   |  IMM    |   YES   |   NO     | MEMORY   |
| STORE    |   NO    |   NO   |  YES   |  IMM    |   YES   |   YES    | ---      |
| BRANCH   |   NO    |   NO   |   NO   |  REG    |   YES   |   YES    | ---      |
| LUI      |   YES   |   NO   |   NO   |  ---    |   NO    |   NO     | IMM      |
| AUIPC    |   YES   |   NO   |   NO   |  ---    |   NO    |   NO     | TARGET   |
| JAL      |   YES   |   NO   |   NO   |  ---    |   NO    |   NO     | NEXT_ADDR|
| JALR     |   YES   |   NO   |   NO   |  IMM    |   YES   |   NO     | NEXT_ADDR|
+----------+---------+--------+--------+---------+---------+----------+----------+

*/

//===================================================================================================
//RTL CODE
//===================================================================================================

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
	     alu_ctrl = `ALU_DEFAULT;
    	end
    end	
    // SYSTEM (ECALL/EBREAK/MRET/CSR read-write variants)
    else if (op_code == `OPCODE_SYSTEM) begin
        if (fn_3 == `FUNCT3_0) begin
            // ECALL/EBREAK/MRET - no register write, no CSR access
            op_code_id = op_code;
            fn_3_id    = fn_3;
        end
        else if (fn_3 == `FUNCT3_1 || fn_3 == `FUNCT3_2 || fn_3 == `FUNCT3_3) begin
            // CSR reg-source variants (CSRRW/CSRRS/CSRRC)
            reg_wr     = 1'b1;
            use_rs1    = 1'b1;
            result_src = `RESULT_CSR;
            op_code_id = op_code;
            fn_3_id    = fn_3;
        end
        else if (fn_3 == `FUNCT3_5 || fn_3 == `FUNCT3_6 || fn_3 == `FUNCT3_7) begin
            // CSR imm-source variants (CSRRWI/CSRRSI/CSRRCI)
            reg_wr     = 1'b1;
            result_src = `RESULT_CSR;
            op_code_id = op_code;
            fn_3_id    = fn_3;
        end
        // fn_3 == FUNCT3_4: reserved/illegal - op_code_id stays OPCODE_DEFAULT
    end
end

endmodule
