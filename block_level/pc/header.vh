`ifndef HEADER_VH
`define HEADER_VH


// ============================================================
// INSTRUCTION SIZE
// ============================================================
`define PC_WIDTH 32
`define DATA_WIDTH 32
// ============================================================
// OPCODES (7-bit)
// ============================================================
`define OPCODE_LUI         7'b0110111
`define OPCODE_AUIPC       7'b0010111
`define OPCODE_ENV         7'b1110011
`define OPCODE_DEFAULT     7'b0000000

// ============================================================
// FUNCT7 (7-bit)
// ============================================================
`define FUNCT7_NORMAL      7'b0000000
`define FUNCT7_MEXT        7'b0000001
`define FUNCT7_ALT         7'b0100000

// ============================================================
// FUNCT3 (3-bit)
// ============================================================
`define FUNCT3_0           3'b000
`define FUNCT3_1           3'b001
`define FUNCT3_2           3'b010
`define FUNCT3_3           3'b011
`define FUNCT3_4           3'b100
`define FUNCT3_5           3'b101
`define FUNCT3_6           3'b110
`define FUNCT3_7           3'b111

// ============================================================
// RESULT SOURCE (3-bit)
// ============================================================
`define RESULT_ALU         3'b000
`define RESULT_MEM         3'b001
`define RESULT_NEXT_ADDR   3'b010
`define RESULT_TARGET      3'b011
`define RESULT_IMM_EX      3'b100
`define RESULT_MD          3'b101
`define RESULT_CSR         3'b110

// ============================================================
// IMMEDIATE SOURCE (3-bit)
// ============================================================
`define IMM_ITYPE          3'b000
`define IMM_STYPE          3'b001
`define IMM_BTYPE          3'b010
`define IMM_LUI            3'b011
`define IMM_AUIPC          3'b100
`define IMM_JAL            3'b101
`define IMM_JALR           3'b110

// ============================================================
// ALU OPERATIONS — R-TYPE (6-bit)
// ============================================================
`define ALU_DEFAULT        6'd0
`define ALU_ADD            6'd1
`define ALU_SUB            6'd2
`define ALU_XOR            6'd3
`define ALU_OR             6'd4
`define ALU_AND            6'd5
`define ALU_SLL            6'd6
`define ALU_SRL            6'd7
`define ALU_SRA            6'd8
`define ALU_SLT            6'd9
`define ALU_SLTU           6'd10

// ============================================================
// ALU OPERATIONS — I-TYPE (6-bit)
// ============================================================
`define ALU_ADDI           6'd11
`define ALU_XORI           6'd12
`define ALU_ORI            6'd13
`define ALU_ANDI           6'd14
`define ALU_SLLI           6'd15
`define ALU_SRLI           6'd16
`define ALU_SRAI           6'd17
`define ALU_SLTI           6'd18
`define ALU_SLTIU          6'd19

// ============================================================
// ALU OPERATIONS — LOAD (6-bit)
// ============================================================
`define ALU_LB             6'd20
`define ALU_LH             6'd21
`define ALU_LW             6'd22
`define ALU_LBU            6'd23
`define ALU_LHU            6'd24

// ============================================================
// ALU OPERATIONS — STORE (6-bit)
// ============================================================
`define ALU_SB             6'd25
`define ALU_SH             6'd26
`define ALU_SW             6'd27

// ============================================================
// ALU OPERATIONS — BRANCH (6-bit)
// ============================================================
`define ALU_BEQ            6'd28
`define ALU_BNE            6'd29
`define ALU_BLT            6'd30
`define ALU_BGE            6'd31
`define ALU_BLTU           6'd32
`define ALU_BGEU           6'd33

// ============================================================
// ALU OPERATIONS — JUMP (6-bit)
// ============================================================
`define ALU_JALR           6'd34

// ============================================================
// ALU OPERATIONS — M-EXTENSION (6-bit)
// ============================================================
`define ALU_MUL            6'd35
`define ALU_DIV            6'd36
`define ALU_REM            6'd37
`define ALU_REMU           6'd38
`define ALU_MULH           6'd39
`define ALU_DIVU           6'd40
`define ALU_MULSU         6'd41
`define ALU_MULU          6'd42

// ============================================================
// PC_SRC VALUES (3-bit)
// ============================================================

`define PC_SRC_WIDTH       3
`define PC_NEXT_IN   3'd0
`define PC_TARGET    3'd1
`define JALR_PC      3'd2
`define MRET_PC      3'd3
`define TRAP_PC      3'd4

// ============================================================
// INTERRUPT_CODE (4-bit)
// ============================================================

`define SOFTWARE_INTERRUPT  4'd3
`define TIMER_INTERRUPT     4'd7
`define EXTERNAL_INTERRUPT  4'd11

// ============================================================
// EXCEPTION_CODE (4-bit)
// ============================================================

`define INSTRUCTION_ADDRESS_MISALIGNED  4'd0
`define INSTRUCTION_ACCESS_FAULT        4'd1
`define ILLEGAL_INSTRUCTION             4'd2
`define EBREAK                          4'd3
`define LOAD_MISALIGNED                 4'd4
`define LOAD_FAULT                      4'd5
`define STORE_MISALIGNED                4'd6
`define STORE_FAULT                     4'd7
`define ECALL                           4'd11

// ============================================================
// MIE_BITS (4-bit)
// ============================================================

`define MIE                          32'h00000888
`define MSIE                         32'h00000008
`define MTIE                         32'h00000080
`define MEIE                         32'h00000800



`endif  
`define INSTR_WIDTH 32
`define OPC_WIDTH 7
`define REG_ADDR_WIDTH 5
`define ADDR_WIDTH     32
`define RESULT_SRC_WIDTH 3
`define ALUOP_WIDTH    6
`define FWD_WIDTH      2

`define F3_WIDTH         3
`define F7_WIDTH         7
`define REG_DEPTH        32

`define PC_INCREMENT     4

`define OPC_R_TYPE       7'b0110011
`define OPC_I_ARITH      7'b0010011
`define OPC_LOAD         7'b0000011
`define OPC_STORE        7'b0100011
`define OPC_BRANCH       7'b1100011
`define OPC_JAL          7'b1101111
`define OPC_JALR         7'b1100111
`define OPC_FENCE        7'b0001111
`define OPC_SYSTEM       7'b1110011

`define RESULT_PC_NEXT   3'b010
`define RESULT_PC_TARGET 3'b011
`define RESULT_CSR_RDATA 3'b110

// OPC aliases (seq_item uses OPC_ prefix, header uses OPCODE_ prefix)
`define OPC_ENV          `OPCODE_ENV

`define OPC_LUI          7'b0110111
`define OPC_AUIPC        7'b0010111
`define OPC_BRANCH       7'b1100011
`define OPC_FENCE        7'b0001111
`define OPC_I_ARITH      7'b0010011
`define OPC_JAL          7'b1101111
`define OPC_JALR         7'b1100111
`define OPC_LOAD         7'b0000011
`define OPC_R_TYPE       7'b0110011
`define OPC_STORE        7'b0100011
`define OPC_SYSTEM       7'b1110011

// F7_ aliases mapping to FUNCT7_ defines
`define F7_NORMAL    `FUNCT7_NORMAL
`define F7_MEXT      `FUNCT7_MEXT
`define F7_ALT       `FUNCT7_ALT

// F3_ aliases mapping to FUNCT3_ defines  
`define F3_0         `FUNCT3_0
`define F3_1         `FUNCT3_1
`define F3_2         `FUNCT3_2
`define F3_3         `FUNCT3_3
`define F3_4         `FUNCT3_4
`define F3_5         `FUNCT3_5
`define F3_6         `FUNCT3_6
`define F3_7         `FUNCT3_7

`define RESET_CYCLES      5
`define PC_RESET_VECTOR   32'h00000000

`define I_TYPE            3'b000
`define S_TYPE            3'b001

// PC_SRC aliases for pc.v
`define PC_NEXT       3'd0
`define PC_JALR       3'd2
`define PC_MRET       3'd3
`define PC_TRAP       3'd4
`define PC_SRC_WIDTH  3
