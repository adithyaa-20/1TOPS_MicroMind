`ifndef RISCV_DEFINES_SV
`define RISCV_DEFINES_SV

// ============================================================
// FILE    : riscv_defines.sv
// PROJECT : RISC-V RV32IM Custom 3-Stage Pipeline
// PURPOSE : Chip-level defines for ALL 20 blocks
//           Derived from actual microarchitecture schematic
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

// ─────────────────────────────────────────────────────────────
// SECTION 1 — GLOBAL WIDTHS
// Used by: ALL 20 blocks
// ─────────────────────────────────────────────────────────────

`define DATA_WIDTH          32
`define ADDR_WIDTH          32
`define INSTR_WIDTH         32
`define BYTE_WIDTH           8
`define HALF_WIDTH          16

// ─────────────────────────────────────────────────────────────
// SECTION 2 — PC REG & INST FETCH
// Used by: PC_REG, INST_FETCH, PREFETCH_BUFFER, IF/ID REG
// Signals: MNEXT_PC, TRAP_PC, PC_NEXT_IN,
//          PC_TARGET, JALR_PC, PC_FREEZE
// ─────────────────────────────────────────────────────────────

`define PC_RESET_VECTOR     32'h00000000
`define PC_INCREMENT        32'h00000004

// PC MUX select — from schematic mux inputs
`define PC_SEL_WIDTH         3
`define PC_SEL_MNEXT      3'b000   // normal PC+4
`define PC_SEL_TRAP       3'b001   // trap/exception PC
`define PC_SEL_NEXT_IN    3'b010   // branch resolved PC
`define PC_SEL_TARGET     3'b011   // branch/jump target
`define PC_SEL_JALR       3'b100   // JALR indirect

// Prefetch Buffer
`define PREFETCH_DEPTH       4     // depth of prefetch buffer
`define PREFETCH_PTR_WIDTH   2     // pointer width log2(4)

// ─────────────────────────────────────────────────────────────
// SECTION 3 — IF/ID PIPELINE REGISTER
// Used by: IF/ID REG, HAZARD UNIT, INST DECODER
// Signals: INST_OUT[31:0], PC_OUT, STALL, FLUSH
// ─────────────────────────────────────────────────────────────

`define IFID_INST_WIDTH     32
`define IFID_PC_WIDTH       32

// Instruction field positions within IF/ID register output
`define IFID_OPCODE_HI       6
`define IFID_OPCODE_LO       0
`define IFID_RD_HI          11
`define IFID_RD_LO           7
`define IFID_FUNCT3_HI      14
`define IFID_FUNCT3_LO      12
`define IFID_RS1_HI         19
`define IFID_RS1_LO         15
`define IFID_RS2_HI         24
`define IFID_RS2_LO         20
`define IFID_FUNCT7_HI      31
`define IFID_FUNCT7_LO      25

// CSR address and func extracted from IF/ID INST OUT
// as seen in schematic: INST_OUT[31:20]=CSR_ADDR, INST_OUT[14:12]=CSR_FUNC
`define IFID_CSR_ADDR_HI    31
`define IFID_CSR_ADDR_LO    20
`define IFID_CSR_FUNC_HI    14
`define IFID_CSR_FUNC_LO    12

// ─────────────────────────────────────────────────────────────
// SECTION 4 — INSTRUCTION DECODER
// Used by: INST_DECODER, INST_DECODER_MET, CONTROL UNIT
// Signals: op_code, fn_3, fn_7, rd, rs1, rs2
//          ECALL, EBREAK, MRET, CSR_ENABLE, ILLEGAL_INST
// ─────────────────────────────────────────────────────────────

// Opcode encodings [6:0]
`define OPC_WIDTH            7
`define OPC_R_TYPE        7'b0110011   // ADD SUB AND OR XOR SLL SRL SRA SLT SLTU
`define OPC_I_ARITH       7'b0010011   // ADDI ANDI ORI XORI SLTI SLTIU SLLI SRLI SRAI
`define OPC_LOAD          7'b0000011   // LW LH LB LHU LBU
`define OPC_STORE         7'b0100011   // SW SH SB
`define OPC_BRANCH        7'b1100011   // BEQ BNE BLT BGE BLTU BGEU
`define OPC_JAL           7'b1101111
`define OPC_JALR          7'b1100111
`define OPC_LUI           7'b0110111
`define OPC_AUIPC         7'b0010111
`define OPC_SYSTEM        7'b1110011   // ECALL EBREAK MRET CSR*
`define OPC_FENCE         7'b0001111
`define OPC_M_EXT         7'b0110011   // MUL DIV REM (same as R-type, funct7=0000001)

// funct3 encodings [14:12]
`define F3_WIDTH             3
`define F3_ADD_SUB        3'b000
`define F3_SLL            3'b001
`define F3_SLT            3'b010
`define F3_SLTU           3'b011
`define F3_XOR            3'b100
`define F3_SRL_SRA        3'b101
`define F3_OR             3'b110
`define F3_AND            3'b111
`define F3_BEQ            3'b000
`define F3_BNE            3'b001
`define F3_BLT            3'b100
`define F3_BGE            3'b101
`define F3_BLTU           3'b110
`define F3_BGEU           3'b111
`define F3_LB             3'b000
`define F3_LH             3'b001
`define F3_LW             3'b010
`define F3_LBU            3'b100
`define F3_LHU            3'b101
`define F3_SB             3'b000
`define F3_SH             3'b001
`define F3_SW             3'b010
`define F3_MUL            3'b000
`define F3_MULH           3'b001
`define F3_MULHSU         3'b010
`define F3_MULHU          3'b011
`define F3_DIV            3'b100
`define F3_DIVU           3'b101
`define F3_REM            3'b110
`define F3_REMU           3'b111
`define F3_CSRRW          3'b001
`define F3_CSRRS          3'b010
`define F3_CSRRC          3'b011
`define F3_CSRRWI         3'b101
`define F3_CSRRSI         3'b110
`define F3_CSRRCI         3'b111

// funct7 encodings [31:25]
`define F7_WIDTH             7
`define F7_NORMAL         7'b0000000
`define F7_ALT            7'b0100000   // SUB SRA
`define F7_MEXT           7'b0000001   // MUL DIV REM

// Register address widths
`define REG_ADDR_WIDTH       5
`define REG_DEPTH           32

// Decoder flag outputs — seen directly in schematic
`define DEC_FLAG_ECALL       1
`define DEC_FLAG_EBREAK      1
`define DEC_FLAG_MRET        1
`define DEC_FLAG_CSR_EN      1
`define DEC_FLAG_ILLEGAL     1

// ─────────────────────────────────────────────────────────────
// SECTION 5 — EXTEND UNIT
// Used by: EXTEND, ID/EXE REG, ALU, BRANCH
// Signals: imm[31:7], imm_src[2:0], imm_ex[31:0]
// ─────────────────────────────────────────────────────────────

`define IMM_WIDTH           25   // imm[31:7]
`define IMM_SRC_WIDTH        3

// imm_src encodings — from schematic extend block
`define I_TYPE            3'b000   // ADDI LW JALR etc
`define S_TYPE            3'b001   // SW SH SB
`define B_TYPE            3'b010   // BEQ BNE BLT BGE
`define U_LUI             3'b011   // LUI
`define U_AUIPC           3'b100   // AUIPC
`define J_TYPE            3'b101   // JAL
`define I_JALR            3'b110   // JALR
`define IMM_UNDEF         3'b111   // default/undefined

// ─────────────────────────────────────────────────────────────
// SECTION 6 — REG FILE UNIT
// Used by: REG_FILE, DECODER, CONTROL, WRITEBACK
// Signals: rs1, rs2, rd, wd3, we3, rd1, rd2
// ─────────────────────────────────────────────────────────────

`define RF_ADDR_WIDTH        5
`define RF_DATA_WIDTH       32
`define RF_DEPTH            32
`define RF_RD1_WIDTH        32
`define RF_RD2_WIDTH        32
`define RF_WE_WIDTH          1

// ─────────────────────────────────────────────────────────────
// SECTION 7 — CONTROL UNIT
// Used by: CONTROL UNIT, ID/EXE REG, HAZARD UNIT
// Signals seen in schematic:
//   result_wr_d, mem_wr_d, mem_r_d,
//   alu_src_d, alu_dec_d, alu_src_b,
//   result_wr_le, mem_wr_le, stall_id
// ─────────────────────────────────────────────────────────────

// ALU operation control (from control unit to ALU decoder)
`define ALUOP_WIDTH          2
`define ALUOP_ADD         2'b00   // force ADD — load/store address
`define ALUOP_SUB         2'b01   // force SUB — branch compare
`define ALUOP_DECODE      2'b10   // decode from funct3/funct7
`define ALUOP_MEXT        2'b11   // M-extension operation

// ALU source select
`define ALU_SRC_REG       1'b0    // operand from register file
`define ALU_SRC_IMM       1'b1    // operand from immediate

// Result source select — matches schematic result mux 000-110
`define RESULT_SRC_WIDTH     3
`define RESULT_ALU        3'b000  // ALU result
`define RESULT_MEM        3'b001  // data memory read
`define RESULT_PC_NEXT    3'b010  // PC+4 (JAL/JALR link)
`define RESULT_PC_TARGET  3'b011  // branch target address
`define RESULT_IMM_EX     3'b100  // extended immediate (LUI/AUIPC)
`define RESULT_RESERVED   3'b101  // reserved
`define RESULT_CSR_RDATA  3'b110  // CSR read data

// Memory control
`define MEM_WR_WIDTH         1
`define MEM_RD_WIDTH         1

// Register write enable
`define REG_WR_WIDTH         1

// ─────────────────────────────────────────────────────────────
// SECTION 8 — ID/EXE PIPELINE REGISTER
// Used by: ID/EXE REG, ALU, HAZARD, FORWARD, MULDIVU
// Signals: ALU_CTRL, RD_1, RD_2, RD, PC_OUT
//          MEM_WR_LE, RESULT_WR_LE, IMM_EX, IMM_WR_LE
// ─────────────────────────────────────────────────────────────

`define IDEXE_ALU_CTRL_WIDTH  4
`define IDEXE_RD1_WIDTH      32
`define IDEXE_RD2_WIDTH      32
`define IDEXE_RD_WIDTH        5
`define IDEXE_PC_WIDTH       32
`define IDEXE_IMM_WIDTH      32

// ─────────────────────────────────────────────────────────────
// SECTION 9 — ALU
// Used by: ALU, ALU DECODER, RESULT MUX
// Signals: DATA1, DATA2, ALU_RESULT, ZERO, FW_1, FW_2
// ─────────────────────────────────────────────────────────────

`define ALU_OP_WIDTH         4
`define ALU_ADD           4'b0000
`define ALU_SUB           4'b0001
`define ALU_AND           4'b0010
`define ALU_OR            4'b0011
`define ALU_XOR           4'b0100
`define ALU_SLL           4'b0101
`define ALU_SRL           4'b0110
`define ALU_SRA           4'b0111
`define ALU_SLT           4'b1000
`define ALU_SLTU          4'b1001
`define ALU_LUI           4'b1010   // pass B operand for LUI
`define ALU_MUL           4'b1011   // trigger MULDIVU
`define ALU_DIV           4'b1100
`define ALU_REM           4'b1101

// Forwarding mux select — FW_1, FW_2 from HAZARD UNIT
`define FWD_WIDTH            2
`define FWD_NONE          2'b00   // use register file value
`define FWD_MEM           2'b01   // forward from MEM/WB stage
`define FWD_WB            2'b10   // forward from WB result

// ─────────────────────────────────────────────────────────────
// SECTION 10 — PC SRC CTRL UNIT
// Used by: PC_SRC_CTRL, BRANCH_RESOLVE, ID/EXE REG
// Signals: ZERO, TRAP_TAKEN, TRAP_FLUSH, ALU_RESULT, PC_TARGET
// ─────────────────────────────────────────────────────────────

`define PC_SRC_WIDTH         1
`define PC_SRC_NEXT       1'b0    // PC + 4
`define PC_SRC_BRANCH     1'b1    // branch/jump target

// Branch conditions based on funct3 and ALU ZERO flag
`define BRC_EQ            3'b000   // BEQ — branch if ZERO=1
`define BRC_NE            3'b001   // BNE — branch if ZERO=0
`define BRC_LT            3'b100   // BLT
`define BRC_GE            3'b101   // BGE
`define BRC_LTU           3'b110   // BLTU
`define BRC_GEU           3'b111   // BGEU

// ─────────────────────────────────────────────────────────────
// SECTION 11 — HAZARD UNIT
// Used by: HAZARD UNIT, IF/ID REG, ID/EXE REG, PC REG
// Signals seen in schematic:
//   STALL_1, INST_19_15, INST_24_20
//   rd_lw, REG_WIN, MEM_WR
//   Outputs: PC_FREEZE, IFID_FLUSH, IFID_STALL
//            IDEXE_FLUSH, STALL_BUFFER
//            FW_1, FW_2, MU_BUSY, STALL_D
// ─────────────────────────────────────────────────────────────

`define HAZ_RS1_WIDTH        5    // INST[19:15]
`define HAZ_RS2_WIDTH        5    // INST[24:20]
`define HAZ_RD_WIDTH         5
`define HAZ_STALL_WIDTH      1
`define HAZ_FLUSH_WIDTH      1
`define HAZ_FW_WIDTH         2

// Stall sources
`define STALL_LOAD_USE    1'b1   // load-use hazard
`define STALL_MU_BUSY     1'b1   // multiply/divide not done

// ─────────────────────────────────────────────────────────────
// SECTION 12 — FLUSH BUFFER & INST DECODER MET
// Used by: FLUSH_BUFFER, INST_DECODER_MET, PC_SRC_CTRL
// Signals: TRAP_FLUSH, TRAP_TAKEN, BUFFER_EMPTY
// ─────────────────────────────────────────────────────────────

`define FLUSH_BUF_DEPTH      4
`define FLUSH_BUF_PTR_WIDTH  2

// ─────────────────────────────────────────────────────────────
// SECTION 13 — DATA BUS / LOAD STORE UNIT
// Used by: DATA_BUS, LSU, TRAP_HANDLER
// Signals: MEM_WR, MEM_RD, ADDR, WDATA, RDATA
//          LSS_CLEAR, INST_ADDR_MISALIGNED
//          LOAD_FAULT, STORE_FAULT
//          ALU_MISALIGN_LOAD, ALU_MISALIGN_STORE
// ─────────────────────────────────────────────────────────────

`define DMEM_DEPTH          256
`define DMEM_ADDR_WIDTH       8
`define DMEM_DATA_WIDTH      32
`define DMEM_BASE_ADDR    32'h00010000
`define DMEM_BYTE_EN_WIDTH    4

// Byte enables
`define BE_BYTE           4'b0001
`define BE_HALF           4'b0011
`define BE_WORD           4'b1111

// LSU operation size — from funct3
`define LSU_LB            3'b000
`define LSU_LH            3'b001
`define LSU_LW            3'b010
`define LSU_LBU           3'b100
`define LSU_LHU           3'b101
`define LSU_SB            3'b000
`define LSU_SH            3'b001
`define LSU_SW            3'b010

// Misalignment — seen in schematic: INST_ADDR_MISALIGNED, LSS_CLEAR
`define LSU_MISALIGN_WORD  2'b00   // word address must be 4-byte aligned
`define LSU_MISALIGN_HALF  2'b01   // half address must be 2-byte aligned

// ─────────────────────────────────────────────────────────────
// SECTION 14 — MULDIVU UNIT (RV32M)
// Used by: MULDIVU, ID/EXE REG, HAZARD UNIT, RESULT MUX
// Signals: ALU_CTRL, RD_1, RD_2, CLK, RST
//          MU_RESULT, MU_BUSY
// ─────────────────────────────────────────────────────────────

`define MUL_OP_WIDTH         2
`define MUL_MUL           2'b00   // MUL    lower 32 bits
`define MUL_MULH          2'b01   // MULH   upper 32 signed×signed
`define MUL_MULHSU        2'b10   // MULHSU upper 32 signed×unsigned
`define MUL_MULHU         2'b11   // MULHU  upper 32 unsigned×unsigned

`define DIV_OP_WIDTH         2
`define DIV_DIV           2'b00   // DIV  signed
`define DIV_DIVU          2'b01   // DIVU unsigned
`define DIV_REM           2'b10   // REM  signed
`define DIV_REMU          2'b11   // REMU unsigned

`define MU_RESULT_WIDTH     32
`define MU_LATENCY_MAX      32   // max cycles for division
`define DIV_BY_ZERO_RESULT  32'hFFFFFFFF
`define DIV_OVERFLOW_RESULT 32'h80000000

// ─────────────────────────────────────────────────────────────
// SECTION 15 — TRAP HANDLER
// Used by: TRAP_HANDLER, CSR UNIT, PC REG
// Signals seen in schematic:
//   EXCEP_TAKEN, EXCEP_CODE
//   EX_PC_LOCATION, MTVAL_DATA
//   INTERRUPT_TAKEN, INTERRUPT_CODE
//   BAD_ADDRESS
//   Inputs: INSTRUCTION_ACCESS_FAULT
//           ALU_MISALIGN_LOAD, ALU_MISALIGN_STORE
//           LOAD_FAULT, STORE_FAULT
//           INST_DECODER_ECALL, INST_DECODER_EBREAK
//           IFID_REGISTER_PC_OUT, IDEXE_REGISTER_PC_OUT
//           PLIC_IRQ_EXTERNAL, CLINT_IRQ_TIMER
//           CLINT_IRQ_SOFTWARE
// ─────────────────────────────────────────────────────────────

// Exception cause codes (MCAUSE values)
`define CAUSE_INSTR_MISALIGN  32'h00000000
`define CAUSE_INSTR_FAULT     32'h00000001
`define CAUSE_ILLEGAL_INSTR   32'h00000002
`define CAUSE_BREAKPOINT      32'h00000003
`define CAUSE_LOAD_MISALIGN   32'h00000004
`define CAUSE_LOAD_FAULT      32'h00000005
`define CAUSE_STORE_MISALIGN  32'h00000006
`define CAUSE_STORE_FAULT     32'h00000007
`define CAUSE_ECALL_M         32'h0000000B

// Interrupt cause codes
`define CAUSE_SW_INTERRUPT    32'h80000003
`define CAUSE_TIMER_INTERRUPT 32'h80000007
`define CAUSE_EXT_INTERRUPT   32'h8000000B
`define CAUSE_INT_BIT         32'h80000000  // MSB set = interrupt

// Trap handler signal widths
`define EXCEP_CODE_WIDTH     32
`define MTVAL_WIDTH          32
`define EX_PC_WIDTH          32

// ─────────────────────────────────────────────────────────────
// SECTION 16 — CSR UNIT
// Used by: CSR UNIT, TRAP HANDLER, RESULT MUX
// Signals seen in schematic:
//   CSR_ADDR[11:0], CSR_FUNC[2:0], CSR_WDATA
//   CSR_RDATA, GLOBAL_MIE, IMM_BITS
//   MRET_PC, TRAP_PC
//   INST_DECODER_CSR_ENABLE, INST_DECODER_MRET
// ─────────────────────────────────────────────────────────────

`define CSR_ADDR_WIDTH       12
`define CSR_DATA_WIDTH       32
`define CSR_FUNC_WIDTH        3

// Standard CSR addresses
`define CSR_MSTATUS       12'h300
`define CSR_MISA          12'h301
`define CSR_MIE           12'h304
`define CSR_MTVEC         12'h305
`define CSR_MSCRATCH      12'h340
`define CSR_MEPC          12'h341
`define CSR_MCAUSE        12'h342
`define CSR_MTVAL         12'h343
`define CSR_MIP           12'h344
`define CSR_MCYCLE        12'hB00
`define CSR_MINSTRET      12'hB02

// CSR operation types (from funct3)
`define CSR_RW            3'b001   // CSRRW
`define CSR_RS            3'b010   // CSRRS
`define CSR_RC            3'b011   // CSRRC
`define CSR_RWI           3'b101   // CSRRWI
`define CSR_RSI           3'b110   // CSRRSI
`define CSR_RCI           3'b111   // CSRRCI

// MSTATUS bit positions
`define MSTATUS_MIE_BIT    3       // machine interrupt enable
`define MSTATUS_MPIE_BIT   7       // previous interrupt enable
`define MSTATUS_MPP_HI    12
`define MSTATUS_MPP_LO    11

// MIE / MIP bit positions
`define MIE_MSIE_BIT       3       // machine software interrupt
`define MIE_MTIE_BIT       7       // machine timer interrupt
`define MIE_MEIE_BIT      11       // machine external interrupt

// Interrupt sources — seen in schematic
`define IRQ_PLIC_EXTERNAL  1       // from PLIC
`define IRQ_CLINT_TIMER    1       // from CLINT
`define IRQ_CLINT_SOFTWARE 1       // from CLINT

// ─────────────────────────────────────────────────────────────
// SECTION 17 — INSTRUCTION MEMORY
// Used by: INST_FETCH, PC_REG, PREFETCH_BUFFER
// ─────────────────────────────────────────────────────────────

`define IMEM_DEPTH        1024
`define IMEM_ADDR_WIDTH     10
`define IMEM_BASE_ADDR    32'h00000000
`define IMEM_INIT_FILE    "program.hex"
`define INSTR_ACCESS_FAULT 1       // access fault signal width

// ─────────────────────────────────────────────────────────────
// SECTION 18 — RESULT MUX (WRITEBACK)
// Used by: RESULT_MUX, REG_FILE WRITE, CSR_UNIT
// Signals: 000-110 select from schematic
// ─────────────────────────────────────────────────────────────

// Already defined in SECTION 7 — RESULT_SRC_WIDTH and encodings
// Additional writeback signals
`define WB_DATA_WIDTH       32
`define WB_RD_WIDTH          5
`define WB_WE_WIDTH          1

// ─────────────────────────────────────────────────────────────
// SECTION 19 — PIPELINE CONTROL SIGNALS
// Used by: ALL pipeline registers, HAZARD UNIT
// Signals: STALL, FLUSH, FREEZE, ENABLE
// ─────────────────────────────────────────────────────────────

`define PIPE_ENABLE       1'b1
`define PIPE_STALL        1'b0
`define PIPE_FLUSH        1'b1
`define PIPE_FREEZE       1'b1

// Specific pipeline control signal names from schematic
// PC REG    : PC_FREEZE
// IF/ID REG : IFID_STALL, IFID_FLUSH
// ID/EXE REG: IDEXE_FLUSH
// BUFFER    : STALL_BUFFER

// ─────────────────────────────────────────────────────────────
// SECTION 20 — UVM TB MACROS
// Used by: ALL TB components across all 20 blocks
// ─────────────────────────────────────────────────────────────

`define NEW_OBJ \
  function new(string name = ""); \
    super.new(name); \
  endfunction

`define NEW_COMP \
  function new(string name = "", uvm_component parent); \
    super.new(name, parent); \
  endfunction

`define PASS(msg) \
  `uvm_info("PASS", msg, UVM_LOW)

`define FAIL(msg) \
  `uvm_error("FAIL", msg)

`define INFO(tag, msg) \
  `uvm_info(tag, msg, UVM_LOW)

// ─────────────────────────────────────────────────────────────
// SECTION 21 — SIMULATION CONTROL
// Used by: ALL top modules across all 20 blocks
// ─────────────────────────────────────────────────────────────

`define CLK_PERIOD          10    // 10ns = 100MHz
`define RESET_CYCLES         5    // cycles to hold reset
`define MAX_SIM_CYCLES    50000   // safety timeout watchdog

`endif // RISCV_DEFINES_SV
`define PC_WIDTH 32
