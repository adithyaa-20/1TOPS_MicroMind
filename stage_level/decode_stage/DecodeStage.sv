




//=====================================================================
// decode_stage.sv
// Instruction Decode (ID) stage - combinational logic between
// IfIdRegister (IF -> ID) and IdIeRegister (ID -> EX).
//
// Instantiated here : InstructionDecoder, ControlUnit, RegisterFile, ExtendUnit
// NOT instantiated here (top-level, port-connected only):
//   IfIdRegister, IdIeRegister, HazardUnit, TrapHandler, CsrUnit
//=====================================================================

module DecodeStage #(
	parameter INSTRUCTION_WIDTH = 32,
	parameter RD_WIDTH = 5,
	parameter CSR_ADDR_WIDTH = 12,
        parameter FUNCT3 = 3,
        parameter RESULT_SRC = 3,
	parameter OPCODE_WIDTH = 7,
	parameter ALU_CTRL = 6
)(

    // -----------------------------------------------------------------
    // IfIdRegister -> decode_stage (IF -> ID)
    // -----------------------------------------------------------------
    input  logic [INSTRUCTION_WIDTH-1:0] instr_out,

    // -----------------------------------------------------------------
    // EX-stage ResultMux -> RegisterFile.wd
    // Direct combinational bypass; does NOT pass through IdIeRegister
    // -----------------------------------------------------------------
    input  logic [INSTRUCTION_WIDTH-1:0] result_ex,

    // -----------------------------------------------------------------
    // RegisterFile clock/reset
    // -----------------------------------------------------------------
    input  logic         clk,
    input  logic         rst_n,

    // -----------------------------------------------------------------
    // IdIeRegister -> decode_stage (write-back info for EX/WB instr)
    // -----------------------------------------------------------------
    input  logic         reg_wr_ie,
    input  logic [RD_WIDTH-1:0]   rd_ie,

    // -----------------------------------------------------------------
    // decode_stage -> TrapHandler
    // -----------------------------------------------------------------
    output logic         illegal_inst,
    output logic         ecall,
    output logic         ebreak,

    // -----------------------------------------------------------------
    // decode_stage -> CsrUnit
    // -----------------------------------------------------------------
    output logic [CSR_ADDR_WIDTH-1:0]  csr_addr,
    output logic [FUNCT3-1:0]   funct3,
    output logic [RD_WIDTH-1:0]   zimm,
    output logic         csr_imm_sel,
    output logic         csr_enable,
    output logic         mret,

    // -----------------------------------------------------------------
    // decode_stage -> HazardUnit
    // -----------------------------------------------------------------
    output logic         use_rs1,
    output logic         use_rs2,

    // -----------------------------------------------------------------
    // decode_stage -> IdIeRegister (ID -> EX)
    // -----------------------------------------------------------------
    output logic [RD_WIDTH-1:0]   rd_id,
    output logic [OPCODE_WIDTH-1:0]   op_code_id,
    output logic [FUNCT3-1:0]   fn_3_id,
    output logic [RESULT_SRC-1:0]   result_src_id,
    output logic         mem_wr_id,
    output logic         mem_r_id,
    output logic [ALU_CTRL-1:0]   alu_ctrl_id,
    output logic         alu_src_id,
    output logic         reg_wr_id,
    output logic [INSTRUCTION_WIDTH-1:0]  rd_1_id,
    output logic [INSTRUCTION_WIDTH-1:0]  rd_2_id,
    output logic [INSTRUCTION_WIDTH-1:0]  imm_ex_id
);

    // -----------------------------------------------------------------
    // Internal nets - InstructionDecoder outputs
    // -----------------------------------------------------------------
    logic [OPCODE_WIDTH-1:0]  op_code;
    logic [FUNCT3-1:0]  fn_3;
    logic [OPCODE_WIDTH-1:0]  fn_7;
    logic [RD_WIDTH-1:0]  rs_1;
    logic [RD_WIDTH-1:0]  rs_2;
    logic [RD_WIDTH-1:0]  rd;
    logic [INSTRUCTION_WIDTH-1:OPCODE_WIDTH] imm;

    // -----------------------------------------------------------------
    // Internal nets - ControlUnit outputs
    // -----------------------------------------------------------------
    logic [RESULT_SRC-1:0]  result_src;
    logic        mem_wr;
    logic        mem_r;
    logic [ALU_CTRL-1:0]  alu_ctrl;
    logic        alu_src;
    logic        reg_wr;
    logic [RESULT_SRC-1:0]  imm_src;


    // ===================================================================
    // InstructionDecoder
    // ===================================================================
    InstructionDecoder u_InstructionDecoder (
        .inst_out       (instr_out),
        .op_code        (op_code),
        .fn_3           (fn_3),
        .fn_7           (fn_7),
        .rs_1           (rs_1),
        .rs_2           (rs_2),
        .rd             (rd),
        .imm            (imm),
        .zimm           (zimm),
        .csr_imm_sel    (csr_imm_sel),
        .illegal_inst   (illegal_inst),
        .ecall          (ecall),
        .ebreak         (ebreak),
        .csr_enable     (csr_enable),
        .mret           (mret)
    );

    // ===================================================================
    // ControlUnit
    // ===================================================================
    ControlUnit u_ControlUnit (
        .op_code        (op_code),
        .fn_3           (fn_3),
        .fn_7           (fn_7),
        .op_code_id     (op_code_id),
        .fn_3_id        (fn_3_id),
        .result_src     (result_src),
        .mem_wr         (mem_wr),
        .mem_r          (mem_r),
        .alu_ctrl       (alu_ctrl),
        .alu_src        (alu_src),
        .reg_wr         (reg_wr),
        .use_rs1        (use_rs1),
        .use_rs2        (use_rs2),
        .imm_src        (imm_src)
    );

    // ===================================================================
    // RegisterFile
    // Read ports  : addressed by instruction being decoded now
    // Write port  : addressed by instruction in EX/WB (rd_ie/reg_wr_ie)
    // wd          : bypassed directly from EX ResultMux, not via IdIeRegister
    // ===================================================================
    RegisterFile u_RegisterFile (
        .clk            (clk),
        .rst_n          (rst_n),
        .rs1            (rs_1),
        .rs2            (rs_2),          // table said "rs_2 -> rs1" (typo); wired to rs2
        .rd             (rd_ie),
        .reg_wr         (reg_wr_ie),
        .wd             (result_ex),
        .rd1            (rd_1_id),
        .rd2            (rd_2_id)
    );

    // ===================================================================
    // ExtendUnit
    // ===================================================================
    ExtendUnit u_ExtendUnit (
        .imm            (imm[31:7]),
        .imm_src        (imm_src),
        .imm_ex         (imm_ex_id)
    );

    // ===================================================================
    // Direct assigns to IdIeRegister
    // (op_code_id / fn_3_id already driven directly by ControlUnit above)
    // ===================================================================
    assign rd_id         = rd;
    assign result_src_id = result_src;
    assign mem_wr_id     = mem_wr;
    assign mem_r_id      = mem_r;
    assign alu_ctrl_id   = alu_ctrl;
    assign alu_src_id    = alu_src;
    assign reg_wr_id     = reg_wr;

    // ===================================================================
    // Direct slices to CsrUnit
    // ===================================================================
    assign csr_addr = instr_out[31:20];
    assign funct3    = instr_out[14:12];

endmodule
