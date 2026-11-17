`ifndef HEADER_VH
`define HEADER_VH

`define PC_WIDTH             32
`define PC_SRC_WIDTH         3

// ============================================================
// OPCODES (7-bit) — MATCHING ControlUnit
// ============================================================
`define OPCODE_RTYPE       7'b0110011
`define OPCODE_ITYPE       7'b0010011
`define OPCODE_LTYPE       7'b0000011
`define OPCODE_STYPE       7'b0100011
`define OPCODE_BTYPE       7'b1100011
`define OPCODE_LUI         7'b0110111
`define OPCODE_AUIPC       7'b0010111
`define OPCODE_JAL         7'b1101111
`define OPCODE_JALR        7'b1100111
`define OPCODE_SYSTEM      7'b1110011
`define OPCODE_FENCE       7'b0001111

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
// ALU OPERATIONS (6-bit)
// ============================================================
`define ALU_DEFAULT        6'd0

// R-TYPE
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

// I-TYPE
`define ALU_ADDI           6'd11
`define ALU_XORI           6'd12
`define ALU_ORI            6'd13
`define ALU_ANDI           6'd14
`define ALU_SLLI           6'd15
`define ALU_SRLI           6'd16
`define ALU_SRAI           6'd17
`define ALU_SLTI           6'd18
`define ALU_SLTIU          6'd19

// LOAD
`define ALU_LB             6'd20
`define ALU_LH             6'd21
`define ALU_LW             6'd22
`define ALU_LBU            6'd23
`define ALU_LHU            6'd24

// STORE
`define ALU_SB             6'd25
`define ALU_SH             6'd26
`define ALU_SW             6'd27

// BRANCH
`define ALU_BEQ            6'd28
`define ALU_BNE            6'd29
`define ALU_BLT            6'd30
`define ALU_BGE            6'd31
`define ALU_BLTU           6'd32
`define ALU_BGEU           6'd33

// JUMP
`define ALU_JALR           6'd34

// M-EXTENSION
`define ALU_MUL            6'd35
`define ALU_DIV            6'd36
`define ALU_REM            6'd37
`define ALU_REMU           6'd38
`define ALU_MULH           6'd39
`define ALU_DIVU           6'd40
`define ALU_MULSU          6'd41
`define ALU_MULU           6'd42

// ============================================================
// PC_SRC VALUES (3-bit)
// ============================================================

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

// ============================================================
// MUL_DIV_BITS
// ============================================================

`define ZERO_32                      32'h00000000
`define ONE_32                       32'h00000001
`define NEG_ONE_32                   32'hFFFFFFFF
`define INT_MIN_32                   32'h80000000

// ============================================================
// CSR ADDRESS MAP (12-bit)
// ============================================================

`define ADDR_MSTATUS   12'h300
`define ADDR_MIE       12'h304
`define ADDR_MTVEC     12'h305
`define ADDR_MSCRATCH  12'h340
`define ADDR_MEPC      12'h341
`define ADDR_MCAUSE    12'h342
`define ADDR_MTVAL     12'h343
`define ADDR_MIP       12'h344

// -- NEW: Zicsr performance counters (RV32 low/high pairs) --
`define ADDR_MCYCLE     12'hB00
`define ADDR_MCYCLEH    12'hB80
`define ADDR_MINSTRET   12'hB02
`define ADDR_MINSTRETH  12'hB82

// ============================================================
// MSTATUS BIT INDICES
//=============================================================

`define MSTATUS_MIE_BIT   3
`define MSTATUS_MPIE_BIT  7

// ============================================================
// MIP BIT INDICES
// ============================================================

`define MIP_MSIP_BIT   3        // software interrupt pending
`define MIP_MTIP_BIT   7        // timer interrupt pending
`define MIP_MEIP_BIT   11       // external interrupt pending

// ============================================================
// ZICSR FUNCT3[1:0] OPERATION ENCODING
// ============================================================

`define CSR_OP_WRITE  2'b01     //  CSRRW / CSRRWI
`define CSR_OP_SET    2'b10     // CSRRS  / CSRRSI
`define CSR_OP_CLEAR  2'b11     // CSRRC  / CSRRCI

// ============================================================
// MTVEC LAYOUT
// ============================================================

`define MTVEC_MODE_BIT   0

//============================================================
// Memory Access Size (funct3[1:0])
//============================================================

`define MEM_SIZE_BYTE   2'b00
`define MEM_SIZE_HALF   2'b01
`define MEM_SIZE_WORD   2'b10


//============================================================
// AXI4-Lite Response Codes
//============================================================

`define AXI_RESP_OKAY    2'b00
`define AXI_RESP_EXOKAY  2'b01
`define AXI_RESP_SLVERR  2'b10
`define AXI_RESP_DECERR  2'b11


//============================================================
// Write Strobe Values (32-bit Data Bus)
//============================================================

// Single-byte writes
`define WSTRB_BYTE0      4'b0001
`define WSTRB_BYTE1      4'b0010
`define WSTRB_BYTE2      4'b0100
`define WSTRB_BYTE3      4'b1000

// Half-word writes
`define WSTRB_HALF_LOW   4'b0011
`define WSTRB_HALF_HIGH  4'b1100

// Word write
`define WSTRB_WORD       4'b1111


//============================================================
// Prefetch Buffer Parameters
//============================================================

`define DATA_WIDTH          32
`define PREFETCH_DEPTH      4
`define PREFETCH_PTR_WIDTH  2

`endif
