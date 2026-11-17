module DecodeStage #(
        parameter INSTRUCTION_WIDTH = 32,
        parameter RD_WIDTH = 5,
        parameter CSR_ADDR_WIDTH = 12,
        parameter FUNCT3 = 3,
        parameter RESULT_SRC = 3,
        parameter OPCODE_WIDTH = 7,
        parameter ALU_CTRL = 6
)(
    input  logic [INSTRUCTION_WIDTH-1:0] instr_out,
    input  logic [INSTRUCTION_WIDTH-1:0] result_ex,
    input  logic         clk,
    input  logic         rst_n,

    // reg_wr_ie: still needed as-is for anything that wants the HELD
    // write-intent bit (kept for interface compatibility / any future
    // consumer added to this stage).
    input  logic         reg_wr_ie,

    // NEW: qualified one-shot commit pulse from IdIeRegister
    // (reg_wr_ie & ~id_ie_stall). This -- not reg_wr_ie -- is what
    // must drive RegisterFile.reg_wr, since reg_wr_ie is held high
    // for every cycle of a multi-cycle MUL/DIV or load/store stall,
    // not just the one cycle the result is actually valid.
    input  logic         reg_wr_commit,

    input  logic [RD_WIDTH-1:0]   rd_ie,

    output logic         illegal_inst,
    output logic         ecall,
    output logic         ebreak,

    output logic [CSR_ADDR_WIDTH-1:0]  csr_addr,
    output logic [FUNCT3-1:0]   funct3,
    output logic [RD_WIDTH-1:0]   zimm,
    output logic         csr_imm_sel,
    output logic         csr_enable,
    output logic         mret,

    output logic         use_rs1,
    output logic         use_rs2,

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

    logic [OPCODE_WIDTH-1:0]  op_code;
    logic [FUNCT3-1:0]  fn_3;
    logic [OPCODE_WIDTH-1:0]  fn_7;
    logic [RD_WIDTH-1:0]  rs_1;
    logic [RD_WIDTH-1:0]  rs_2;
    logic [RD_WIDTH-1:0]  rd;
    logic [INSTRUCTION_WIDTH-1:OPCODE_WIDTH] imm;

    logic [RESULT_SRC-1:0]  result_src;
    logic        mem_wr;
    logic        mem_r;
    logic [ALU_CTRL-1:0]  alu_ctrl;
    logic        alu_src;
    logic        reg_wr;
    logic [RESULT_SRC-1:0]  imm_src;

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
    // Write port now gated by reg_wr_commit (was reg_wr_ie) -- see the
    // NEW port comment above for why the raw held bit isn't safe here.
    // ===================================================================
    RegisterFile u_RegisterFile (
        .clk            (clk),
        .rst_n          (rst_n),
        .rs1            (rs_1),
        .rs2            (rs_2),
        .rd             (rd_ie),
        .reg_wr         (reg_wr_commit),
        .wd             (result_ex),
        .rd1            (rd_1_id),
        .rd2            (rd_2_id)
    );

    ExtendUnit u_ExtendUnit (
        .imm            (imm[31:7]),
        .imm_src        (imm_src),
        .imm_ex         (imm_ex_id)
    );

    assign rd_id         = rd;
    assign result_src_id = result_src;
    assign mem_wr_id     = mem_wr;
    assign mem_r_id      = mem_r;
    assign alu_ctrl_id   = alu_ctrl;
    assign alu_src_id    = alu_src;
    assign reg_wr_id     = reg_wr;

    assign csr_addr = instr_out[31:20];
    assign funct3    = instr_out[14:12];

endmodule
