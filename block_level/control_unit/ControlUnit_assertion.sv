`ifndef CU_ASSERTIONS_SV
`define CU_ASSERTIONS_SV

// ============================================================
// FILE    : cu_assertions.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : SVA assertion module bound to ControlUnit DUT.
//           Implements all 18 assertions A-01..A-18 from the
//           verification plan Section 6.
//
//           Bound in tb_top via:
//             bind ControlUnit cu_assertions u_cu_assert (
//               .clk        (clk),
//               .op_code    (op_code),
//               .fn_3       (fn_3),
//               .fn_7       (fn_7),
//               .op_code_id (op_code_id),
//               .fn_3_id    (fn_3_id),
//               .result_src (result_src),
//               .mem_wr     (mem_wr),
//               .mem_r      (mem_r),
//               .alu_ctrl   (alu_ctrl),
//               .alu_src    (alu_src),
//               .reg_wr     (reg_wr),
//               .use_rs1    (use_rs1),
//               .use_rs2    (use_rs2),
//               .imm_src    (imm_src)
//             );
//
// NOTE    : ControlUnit is combinational. All assertions use
//           immediate assertion semantics or @(posedge clk)
//           with a short #1 glitch filter where needed.
// ============================================================

`include "header.vh"

module cu_assertions (
    input logic        clk,
    // Inputs
    input logic [6:0]  op_code,
    input logic [2:0]  fn_3,
    input logic [6:0]  fn_7,
    // Outputs
    input logic [6:0]  op_code_id,
    input logic [2:0]  fn_3_id,
    input logic [2:0]  result_src,
    input logic        mem_wr,
    input logic        mem_r,
    input logic [5:0]  alu_ctrl,
    input logic        alu_src,
    input logic        reg_wr,
    input logic        use_rs1,
    input logic        use_rs2,
    input logic [2:0]  imm_src
);

    // ── Helper wires ──────────────────────────────────────────
    wire is_rtype  = (op_code == `OPCODE_RTYPE);
    wire is_itype  = (op_code == `OPCODE_ITYPE);
    wire is_load   = (op_code == `OPCODE_LTYPE);
    wire is_store  = (op_code == `OPCODE_STYPE);
    wire is_branch = (op_code == `OPCODE_BTYPE);
    wire is_jal    = (op_code == `OPCODE_JAL);
    wire is_jalr   = (op_code == `OPCODE_JALR);
    wire is_lui    = (op_code == `OPCODE_LUI);
    wire is_auipc  = (op_code == `OPCODE_AUIPC);
    wire is_fence  = (op_code == `OPCODE_FENCE);
    wire is_valid  = is_rtype | is_itype | is_load | is_store |
                     is_branch | is_jal | is_jalr | is_lui | is_auipc |
                     is_fence;
    wire is_mext   = is_rtype && (fn_7 == `FUNCT7_MEXT);

    // ────────────────────────────────────────────────────────────────
    // A-01 : Store and Branch must never assert reg_wr
    // ────────────────────────────────────────────────────────────────
    property p_a01_reg_wr_no_store_branch;
        @(posedge clk)
        (is_store || is_branch) |-> !reg_wr;
    endproperty
    A01_REG_WR_STORE_BRANCH:
        assert property (p_a01_reg_wr_no_store_branch)
        else $error("A-01 FAIL: reg_wr=1 for op_code=0x%02h (Store/Branch)",
                     op_code);

    // ────────────────────────────────────────────────────────────────
    // A-02 : mem_wr and mem_r are mutually exclusive
    // ────────────────────────────────────────────────────────────────
    property p_a02_mem_mutex;
    	@(posedge clk) 
    	mem_wr |-> !mem_r;
    endproperty
    A02_MEM_MUTEX:
        assert property (p_a02_mem_mutex)
        else $error("A-02 FAIL: mem_wr=1 AND mem_r=1 simultaneously");

    // ────────────────────────────────────────────────────────────────
    // A-03 : mem_wr=1 implies reg_wr=0
    // ────────────────────────────────────────────────────────────────
    property p_a03_mem_wr_no_reg_wr;
        @(posedge clk)
        mem_wr |-> !reg_wr;
    endproperty
    A03_MEM_WR_NO_REG_WR:
        assert property (p_a03_mem_wr_no_reg_wr)
        else $error("A-03 FAIL: mem_wr=1 with reg_wr=1");

    // ────────────────────────────────────────────────────────────────
    // A-04 : mem_r=1 implies mem_wr=0
    // ────────────────────────────────────────────────────────────────
    property p_a04_mem_r_no_mem_wr;
        @(posedge clk)
        mem_r |-> !mem_wr;
    endproperty
    A04_MEM_R_NO_MEM_WR:
        assert property (p_a04_mem_r_no_mem_wr)
        else $error("A-04 FAIL: mem_r=1 with mem_wr=1");

    // ────────────────────────────────────────────────────────────────    // A-05 : op_code_id == op_code for all valid opcodes
    // ────────────────────────────────────────────────────────────────
    property p_a05_opcode_id_passthrough;
    	@(posedge clk) 
    	( is_valid &&
      	!(is_jalr && fn_3 != `FUNCT3_0)
    	) |-> (op_code_id == op_code);
    endproperty
    A05_OPCODE_ID_PASS:
        assert property (p_a05_opcode_id_passthrough)
        else $error("A-05 FAIL: op_code_id=0x%02h != op_code=0x%02h",
                     op_code_id, op_code);

    // ────────────────────────────────────────────────────────────────
    // A-06 : fn_3_id == fn_3 for types that use fn_3
    // ────────────────────────────────────────────────────────────────
    wire uses_fn3 = is_rtype | is_itype | is_load | is_store |
                    is_branch | is_jalr | is_fence;
    property p_a06_fn3_id_passthrough;
    	@(posedge clk) 
    	( uses_fn3 &&
      	!(is_jalr && fn_3 != `FUNCT3_0)
    	) |-> (fn_3_id == fn_3);
    endproperty
    A06_FN3_ID_PASS:
        assert property (p_a06_fn3_id_passthrough)
        else $error("A-06 FAIL: fn_3_id=%0h != fn_3=%0h (op=0x%02h)",
                     fn_3_id, fn_3, op_code);

    // ────────────────────────────────────────────────────────────────
    // A-07 : M-extension → result_src must be RESULT_MD
    // ────────────────────────────────────────────────────────────────
    property p_a07_mext_result_md;
        @(posedge clk)
        is_mext |-> (result_src == `RESULT_MD);
    endproperty
    A07_MEXT_RESULT_MD:
        assert property (p_a07_mext_result_md)
        else $error("A-07 FAIL: M-ext result_src=%0h (expected RESULT_MD=%0h)",
                     result_src, `RESULT_MD);

    // ────────────────────────────────────────────────────────────────
    // A-08 : R-type non-MEXT (fn_7=NORMAL or ALT) → result_src=ALU
    // ────────────────────────────────────────────────────────────────
    property p_a08_rtype_result_alu;
        @(posedge clk)
        (is_rtype && (fn_7 == `FUNCT7_NORMAL || fn_7 == `FUNCT7_ALT))
            |-> (result_src == `RESULT_ALU);
    endproperty
    A08_RTYPE_RESULT_ALU:
        assert property (p_a08_rtype_result_alu)
        else $error("A-08 FAIL: R-type non-MEXT result_src=%0h (expected RESULT_ALU)",
                     result_src);

    // ────────────────────────────────────────────────────────────────
    // A-09 : Load → result_src=RESULT_MEM
    // ────────────────────────────────────────────────────────────────
    property p_a09_load_result_mem;
        @(posedge clk)
        is_load |-> (result_src == `RESULT_MEM);
    endproperty
    A09_LOAD_RESULT_MEM:
        assert property (p_a09_load_result_mem)
        else $error("A-09 FAIL: Load result_src=%0h (expected RESULT_MEM=%0h)",
                     result_src, `RESULT_MEM);

    // ────────────────────────────────────────────────────────────────
    // A-10 : JAL → result_src=RESULT_NEXT_ADDR
    // ────────────────────────────────────────────────────────────────
    property p_a10_jal_result_next;
        @(posedge clk)
        is_jal |-> (result_src == `RESULT_NEXT_ADDR);
    endproperty
    A10_JAL_RESULT_NEXT:
        assert property (p_a10_jal_result_next)
        else $error("A-10 FAIL: JAL result_src=%0h", result_src);

    // ────────────────────────────────────────────────────────────────
    // A-11 : JALR fn_3=0 → result_src=RESULT_NEXT_ADDR
    // ────────────────────────────────────────────────────────────────
    property p_a11_jalr_result_next;
        @(posedge clk)
        (is_jalr && fn_3 == `FUNCT3_0) |-> (result_src == `RESULT_NEXT_ADDR);
    endproperty
    A11_JALR_RESULT_NEXT:
        assert property (p_a11_jalr_result_next)
        else $error("A-11 FAIL: JALR fn3=0 result_src=%0h", result_src);

    // ────────────────────────────────────────────────────────────────
    // A-12 : LUI → result_src=RESULT_IMM_EX
    // ────────────────────────────────────────────────────────────────
    property p_a12_lui_result_imm;
        @(posedge clk)
        is_lui |-> (result_src == `RESULT_IMM_EX);
    endproperty
    A12_LUI_RESULT_IMM:
        assert property (p_a12_lui_result_imm)
        else $error("A-12 FAIL: LUI result_src=%0h", result_src);

    // ────────────────────────────────────────────────────────────────
    // A-13 : AUIPC → result_src=RESULT_TARGET
    // ────────────────────────────────────────────────────────────────
    property p_a13_auipc_result_target;
        @(posedge clk)
        is_auipc |-> (result_src == `RESULT_TARGET);
    endproperty
    A13_AUIPC_RESULT_TARGET:
        assert property (p_a13_auipc_result_target)
        else $error("A-13 FAIL: AUIPC result_src=%0h", result_src);

    // ────────────────────────────────────────────────────────────────
    // A-14 : use_rs2 only for R-type, Store, Branch
    // ────────────────────────────────────────────────────────────────
    property p_a14_use_rs2_only_rstb;
        @(posedge clk)
        use_rs2 |-> (is_rtype || is_store || is_branch);
    endproperty
    A14_USE_RS2_ONLY_RSTB:
        assert property (p_a14_use_rs2_only_rstb)
        else $error("A-14 FAIL: use_rs2=1 for op_code=0x%02h", op_code);

    // ────────────────────────────────────────────────────────────────
    // A-15 : Illegal opcode → mem_wr=0 and mem_r=0
    // ────────────────────────────────────────────────────────────────
    property p_a15_illegal_mem_zero;
        @(posedge clk)
        !is_valid |-> (!mem_wr && !mem_r);
    endproperty
    A15_ILLEGAL_MEM_ZERO:
        assert property (p_a15_illegal_mem_zero)
        else $error("A-15 FAIL: Illegal op_code=0x%02h but mem_wr=%0b mem_r=%0b",
                     op_code, mem_wr, mem_r);

    // ────────────────────────────────────────────────────────────────
    // A-16 : alu_ctrl must never contain X or Z
    // ────────────────────────────────────────────────────────────────
    property p_a16_alu_ctrl_no_xz;
        @(posedge clk) 
        ($time > 100) |-> !$isunknown(alu_ctrl);
	//!$isunknown(alu_ctrl);
    endproperty
    A16_ALU_CTRL_NO_XZ:
        assert property (p_a16_alu_ctrl_no_xz)
        else $error("A-16 FAIL: alu_ctrl has X or Z: %0b", alu_ctrl);

    // ────────────────────────────────────────────────────────────────
    // A-17 : imm_src=IMM_STYPE only when op_code=STORE
    // ────────────────────────────────────────────────────────────────
    property p_a17_imm_stype_only_store;
        @(posedge clk)
        (imm_src == `IMM_STYPE) |-> is_store;
    endproperty
    A17_IMM_STYPE_ONLY_STORE:
        assert property (p_a17_imm_stype_only_store)
        else $error("A-17 FAIL: imm_src=STYPE on op_code=0x%02h", op_code);

    // ────────────────────────────────────────────────────────────────
    // A-18 : imm_src=IMM_BTYPE only when op_code=BRANCH
    // ────────────────────────────────────────────────────────────────
    property p_a18_imm_btype_only_branch;
        @(posedge clk)
        (imm_src == `IMM_BTYPE) |-> is_branch;
    endproperty
    A18_IMM_BTYPE_ONLY_BRANCH:
        assert property (p_a18_imm_btype_only_branch)
        else $error("A-18 FAIL: imm_src=BTYPE on op_code=0x%02h", op_code);

    // ────────────────────────────────────────────────────────────────
    // COVER PROPERTIES — ensure assertion conditions are exercised
    // ────────────────────────────────────────────────────────────────
    C01_STORE_SEEN:      cover property (@(posedge clk) is_store);
    C02_BRANCH_SEEN:     cover property (@(posedge clk) is_branch);
    C03_MEM_MUT_SAFE:    cover property (@(posedge clk) (!mem_wr && !mem_r));
    C04_MEXT_SEEN:       cover property (@(posedge clk) is_mext);
    C05_JAL_SEEN:        cover property (@(posedge clk) is_jal);
    C06_JALR_FN3_0_SEEN: cover property (@(posedge clk) is_jalr && fn_3==`FUNCT3_0);
    C07_LUI_SEEN:        cover property (@(posedge clk) is_lui);
    C08_AUIPC_SEEN:      cover property (@(posedge clk) is_auipc);
    C09_ILLEGAL_SEEN:    cover property (@(posedge clk) !is_valid);
    C10_USE_RS2_SET:     cover property (@(posedge clk) use_rs2);
    C11_FENCE_SEEN:       cover property (@(posedge clk) is_fence);

endmodule : cu_assertions

`endif // CU_ASSERTIONS_SV
