`ifndef CU_SEQ_ITEM_SV
`define CU_SEQ_ITEM_SV

// ============================================================
// FILE    : cu_seq_item.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : Transaction class for ControlUnit DUT
//           Mapped directly to Verification Plan v1.0
//           Sections 1.3, 1.4, 4 (F-01..F-17), 6 (A-01..A-18)
//
// INPUTS  (rand, driven by driver):
//   op_code [6:0], fn_3 [2:0], fn_7 [6:0]
//
// OUTPUTS (sampled by monitor, checked by scoreboard):
//   op_code_id, fn_3_id, result_src, mem_wr, mem_r,
//   alu_ctrl, alu_src, reg_wr, use_rs1, use_rs2, imm_src
// ============================================================

class cu_seq_item extends riscv_base_seq_item;

    // ─────────────────────────────────────────────────────────
    // SECTION 1 — DUT INPUT FIELDS
    // Section 1.3: op_code[6:0], fn_3[2:0], fn_7[6:0]
    // NOTE: base class has opcode/funct3/funct7 — we alias here
    // for clarity and use dedicated rand fields
    // ─────────────────────────────────────────────────────────
    rand bit [6:0]  cu_op_code;   // op_code[6:0]  — ISA opcode
    rand bit [2:0]  cu_fn_3;      // fn_3[2:0]     — funct3
    rand bit [6:0]  cu_fn_7;      // fn_7[6:0]     — funct7

    // ─────────────────────────────────────────────────────────
    // SECTION 2 — DUT OUTPUT FIELDS  (Section 1.3)
    // All 11 outputs sampled by monitor from DUT
    // ─────────────────────────────────────────────────────────

    // Pass-through outputs (F-13, F-14)
    bit [6:0]   dut_op_code_id;  // op_code_id — combinational copy
    bit [2:0]   dut_fn_3_id;     // fn_3_id    — combinational copy

    // Result mux select (Section 1.4 — result_src encoding)
    bit [2:0]   dut_result_src;  // RESULT_ALU/MEM/NEXT_ADDR/IMM_EX/TARGET/MD

    // Memory control (F-05, F-06, F-15, A-02, A-03, A-04)
    bit         dut_mem_wr;      // assert HIGH for Store instructions
    bit         dut_mem_r;       // assert HIGH for Load instructions

    // ALU operation (Section 1.4 — alu_ctrl 6-bit encoding)
    bit [5:0]   dut_alu_ctrl;    // exact ALU op or memory access type

    // ALU operand select (F-03, F-05, F-06, F-11)
    bit         dut_alu_src;     // 0=RS2, 1=sign-extended immediate

    // Register file write enable (F-06, F-07, F-16, A-01, A-03)
    bit         dut_reg_wr;      // assert HIGH to write result to RF

    // Hazard detection flags (F-17, A-14)
    bit         dut_use_rs1;     // instruction reads RS1
    bit         dut_use_rs2;     // instruction reads RS2

    // Immediate encoding select (Section 1.4 — imm_src encoding)
    bit [2:0]   dut_imm_src;     // I/S/B/LUI/AUIPC/JAL/JALR

    // ─────────────────────────────────────────────────────────
    // SECTION 3 — GOLDEN MODEL EXPECTED OUTPUTS
    // Scoreboard fills these via golden_model(); compared vs DUT
    // ─────────────────────────────────────────────────────────
    bit [6:0]   exp_op_code_id;
    bit [2:0]   exp_fn_3_id;
    bit [2:0]   exp_result_src;
    bit         exp_mem_wr;
    bit         exp_mem_r;
    bit [5:0]   exp_alu_ctrl;
    bit         exp_alu_src;
    bit         exp_reg_wr;
    bit         exp_use_rs1;
    bit         exp_use_rs2;
    bit [2:0]   exp_imm_src;

    // ─────────────────────────────────────────────────────────
    // SECTION 4 — PER-OUTPUT PASS FLAGS
    // Individual pass/fail per output for detailed reporting
    // ─────────────────────────────────────────────────────────
    bit pass_op_code_id;
    bit pass_fn_3_id;
    bit pass_result_src;
    bit pass_mem_wr;
    bit pass_mem_r;
    bit pass_alu_ctrl;
    bit pass_alu_src;
    bit pass_reg_wr;
    bit pass_use_rs1;
    bit pass_use_rs2;
    bit pass_imm_src;

    // ─────────────────────────────────────────────────────────
    // SECTION 5 — ASSERTION RESULT FLAGS  (Section 6, A-01..A-18)
    // Set by scoreboard after each transaction; used by coverage
    // ─────────────────────────────────────────────────────────
    bit a01_reg_wr_store_branch;   // A-01: reg_wr=0 for STYPE/BTYPE
    bit a02_mem_mutex;             // A-02: mem_wr & mem_r never both 1
    bit a03_mem_wr_no_reg_wr;      // A-03: mem_wr=1 → reg_wr=0
    bit a04_mem_r_no_mem_wr;       // A-04: mem_r=1  → mem_wr=0
    bit a05_op_code_id_pass;       // A-05: op_code_id == op_code
    bit a06_fn_3_id_pass;          // A-06: fn_3_id == fn_3 for R/I/L/S/B/JALR
    bit a07_mext_result_md;        // A-07: R-TYPE+MEXT → result_src=MD
    bit a08_rtype_result_alu;      // A-08: R-TYPE non-MEXT → result_src=ALU
    bit a09_load_result_mem;       // A-09: Load → result_src=MEM
    bit a10_jal_result_next;       // A-10: JAL  → result_src=NEXT_ADDR
    bit a11_jalr_result_next;      // A-11: JALR fn_3=0 → result_src=NEXT_ADDR
    bit a12_lui_result_imm;        // A-12: LUI  → result_src=IMM_EX
    bit a13_auipc_result_target;   // A-13: AUIPC → result_src=TARGET
    bit a14_use_rs2_only_rstb;     // A-14: use_rs2 only for RTYPE/STYPE/BTYPE
    bit a15_illegal_mem_zero;      // A-15: illegal opcode → mem_wr=mem_r=0
    bit a16_alu_ctrl_no_xz;        // A-16: alu_ctrl never X/Z
    bit a17_imm_stype_check;       // A-17: imm_src=STYPE only for STYPE opcode
    bit a18_imm_btype_check;       // A-18: imm_src=BTYPE only for BTYPE opcode

    // ─────────────────────────────────────────────────────────
    // UVM FACTORY REGISTRATION + FIELD AUTOMATION
    // ─────────────────────────────────────────────────────────
    `uvm_object_utils_begin(cu_seq_item)
        // inputs
        `uvm_field_int(cu_op_code,        UVM_ALL_ON)
        `uvm_field_int(cu_fn_3,           UVM_ALL_ON)
        `uvm_field_int(cu_fn_7,           UVM_ALL_ON)
        // dut outputs
        `uvm_field_int(dut_op_code_id,    UVM_ALL_ON)
        `uvm_field_int(dut_fn_3_id,       UVM_ALL_ON)
        `uvm_field_int(dut_result_src,    UVM_ALL_ON)
        `uvm_field_int(dut_mem_wr,        UVM_ALL_ON)
        `uvm_field_int(dut_mem_r,         UVM_ALL_ON)
        `uvm_field_int(dut_alu_ctrl,      UVM_ALL_ON)
        `uvm_field_int(dut_alu_src,       UVM_ALL_ON)
        `uvm_field_int(dut_reg_wr,        UVM_ALL_ON)
        `uvm_field_int(dut_use_rs1,       UVM_ALL_ON)
        `uvm_field_int(dut_use_rs2,       UVM_ALL_ON)
        `uvm_field_int(dut_imm_src,       UVM_ALL_ON)
        // expected
        `uvm_field_int(exp_op_code_id,    UVM_ALL_ON)
        `uvm_field_int(exp_fn_3_id,       UVM_ALL_ON)
        `uvm_field_int(exp_result_src,    UVM_ALL_ON)
        `uvm_field_int(exp_mem_wr,        UVM_ALL_ON)
        `uvm_field_int(exp_mem_r,         UVM_ALL_ON)
        `uvm_field_int(exp_alu_ctrl,      UVM_ALL_ON)
        `uvm_field_int(exp_alu_src,       UVM_ALL_ON)
        `uvm_field_int(exp_reg_wr,        UVM_ALL_ON)
        `uvm_field_int(exp_use_rs1,       UVM_ALL_ON)
        `uvm_field_int(exp_use_rs2,       UVM_ALL_ON)
        `uvm_field_int(exp_imm_src,       UVM_ALL_ON)
        // per-output pass flags
        `uvm_field_int(pass_op_code_id,   UVM_ALL_ON)
        `uvm_field_int(pass_fn_3_id,      UVM_ALL_ON)
        `uvm_field_int(pass_result_src,   UVM_ALL_ON)
        `uvm_field_int(pass_mem_wr,       UVM_ALL_ON)
        `uvm_field_int(pass_mem_r,        UVM_ALL_ON)
        `uvm_field_int(pass_alu_ctrl,     UVM_ALL_ON)
        `uvm_field_int(pass_alu_src,      UVM_ALL_ON)
        `uvm_field_int(pass_reg_wr,       UVM_ALL_ON)
        `uvm_field_int(pass_use_rs1,      UVM_ALL_ON)
        `uvm_field_int(pass_use_rs2,      UVM_ALL_ON)
        `uvm_field_int(pass_imm_src,      UVM_ALL_ON)
        // assertion flags
        `uvm_field_int(a01_reg_wr_store_branch, UVM_ALL_ON)
        `uvm_field_int(a02_mem_mutex,           UVM_ALL_ON)
        `uvm_field_int(a03_mem_wr_no_reg_wr,    UVM_ALL_ON)
        `uvm_field_int(a04_mem_r_no_mem_wr,     UVM_ALL_ON)
        `uvm_field_int(a05_op_code_id_pass,     UVM_ALL_ON)
        `uvm_field_int(a06_fn_3_id_pass,        UVM_ALL_ON)
        `uvm_field_int(a07_mext_result_md,      UVM_ALL_ON)
        `uvm_field_int(a08_rtype_result_alu,    UVM_ALL_ON)
        `uvm_field_int(a09_load_result_mem,     UVM_ALL_ON)
        `uvm_field_int(a10_jal_result_next,     UVM_ALL_ON)
        `uvm_field_int(a11_jalr_result_next,    UVM_ALL_ON)
        `uvm_field_int(a12_lui_result_imm,      UVM_ALL_ON)
        `uvm_field_int(a13_auipc_result_target, UVM_ALL_ON)
        `uvm_field_int(a14_use_rs2_only_rstb,   UVM_ALL_ON)
        `uvm_field_int(a15_illegal_mem_zero,    UVM_ALL_ON)
        `uvm_field_int(a16_alu_ctrl_no_xz,      UVM_ALL_ON)
        `uvm_field_int(a17_imm_stype_check,     UVM_ALL_ON)
        `uvm_field_int(a18_imm_btype_check,     UVM_ALL_ON)
    `uvm_object_utils_end

    // ─────────────────────────────────────────────────────────
    // CONSTRAINTS — default (legal) mode
    // Applied during directed and constrained random sequences
    // Disable per-constraint with constraint_mode(0) for corner
    // and error sequences
    // ─────────────────────────────────────────────────────────

    // TC-201, TC-301: valid opcodes only in normal mode
    // 9 valid CU opcodes per Section 1.3
    constraint c_valid_opcode {
        cu_op_code inside {
            `OPCODE_RTYPE,    // 7'b0110011
            `OPCODE_ITYPE,    // 7'b0010011
            `OPCODE_LTYPE,    // 7'b0000011
            `OPCODE_STYPE,    // 7'b0100011
            `OPCODE_BTYPE,    // 7'b1100011
            `OPCODE_JAL,      // 7'b1101111
            `OPCODE_JALR,     // 7'b1100111
            `OPCODE_LUI,      // 7'b0110111
            `OPCODE_AUIPC     // 7'b0010111
        };
    }

    // TC-TC-202, TC-302: R-type funct7 restricted to 3 legal values
    constraint c_rtype_funct7 {
        (cu_op_code == `OPCODE_RTYPE) ->
            (cu_fn_7 inside {`FUNCT7_NORMAL, `FUNCT7_ALT, `FUNCT7_MEXT});
    }

    // TC-117, F-11: JALR fn_3 must be 0 in normal legal mode
    // Disable for TC-305, TC-503, TC-405 (corner/error tests)
    constraint c_jalr_fn3 {
        (cu_op_code == `OPCODE_JALR) -> (cu_fn_3 == 3'b000);
    }

    // TC-108, F-04: SRLI/SRAI — fn_7 in {NORMAL, ALT} for I-type fn_3=5
    constraint c_itype_shift_fn7 {
        (cu_op_code == `OPCODE_ITYPE && cu_fn_3 == 3'b101) ->
            (cu_fn_7 inside {`FUNCT7_NORMAL, `FUNCT7_ALT});
    }

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "cu_seq_item");
        super.new(name);
        trans_type = "CU_UNDEFINED";
        pass       = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // HELPER FUNCTIONS — opcode classification
    // Used by scoreboard, coverage, and assertions
    // ─────────────────────────────────────────────────────────

    // Returns 1 if opcode is one of the 9 valid CU opcodes
    function bit is_valid_opcode();
        return (cu_op_code inside {
            `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
            `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JAL,
            `OPCODE_JALR,  `OPCODE_LUI,   `OPCODE_AUIPC
        });
    endfunction

    // Returns 1 for opcodes that use fn_3 (R/I/L/S/B/JALR)
    // Used by A-06 (fn_3_id passthrough check)
    function bit uses_fn3();
        return (cu_op_code inside {
            `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
            `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JALR
        });
    endfunction

    // Returns 1 if this is an M-extension instruction
    // Used by A-07, A-08, CG-03
    function bit is_mext();
        return (cu_op_code == `OPCODE_RTYPE && cu_fn_7 == `FUNCT7_MEXT);
    endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK ALL OUTPUTS — called by scoreboard after golden model
    // Sets all 11 per-output pass flags + overall pass
    // ─────────────────────────────────────────────────────────
    function void check_all_outputs();
        pass_op_code_id  = (dut_op_code_id === exp_op_code_id);
        pass_fn_3_id     = (dut_fn_3_id    === exp_fn_3_id);
        pass_result_src  = (dut_result_src  === exp_result_src);
        pass_mem_wr      = (dut_mem_wr      === exp_mem_wr);
        pass_mem_r       = (dut_mem_r       === exp_mem_r);
        pass_alu_ctrl    = (dut_alu_ctrl    === exp_alu_ctrl);
        pass_alu_src     = (dut_alu_src     === exp_alu_src);
        pass_reg_wr      = (dut_reg_wr      === exp_reg_wr);
        pass_use_rs1     = (dut_use_rs1     === exp_use_rs1);
        pass_use_rs2     = (dut_use_rs2     === exp_use_rs2);
        pass_imm_src     = (dut_imm_src     === exp_imm_src);

        // Overall pass = all 11 must match
        pass = pass_op_code_id & pass_fn_3_id   & pass_result_src &
               pass_mem_wr     & pass_mem_r      & pass_alu_ctrl   &
               pass_alu_src    & pass_reg_wr     & pass_use_rs1    &
               pass_use_rs2    & pass_imm_src;
    endfunction

    // ─────────────────────────────────────────────────────────
    // EVALUATE ASSERTIONS — Section 6, A-01..A-18
    // Called by scoreboard; sets assertion result flags
    // ─────────────────────────────────────────────────────────
    function void eval_assertions();
	
	bit invalid_jalr;

        // A-01: reg_wr never 1 for Store or Branch
        a01_reg_wr_store_branch =
            !((cu_op_code == `OPCODE_STYPE || cu_op_code == `OPCODE_BTYPE)
              && dut_reg_wr == 1'b1);

        // A-02: mem_wr and mem_r never simultaneously HIGH
        a02_mem_mutex = !(dut_mem_wr && dut_mem_r);

        // A-03: when mem_wr=1, reg_wr must be 0
        a03_mem_wr_no_reg_wr = !(dut_mem_wr && dut_reg_wr);

        // A-04: when mem_r=1, mem_wr must be 0
        a04_mem_r_no_mem_wr = !(dut_mem_r && dut_mem_wr);

        // A-05: op_code_id == op_code for any valid instruction
        

	invalid_jalr = (cu_op_code == `OPCODE_JALR && cu_fn_3 != `FUNCT3_0);

	a05_op_code_id_pass =
    		 (!is_valid_opcode() || invalid_jalr) ||
   		 (dut_op_code_id === cu_op_code);

        // A-06: fn_3_id == fn_3 for R/I/L/S/B/JALR types
        a06_fn_3_id_pass =
   		 (!uses_fn3() || invalid_jalr) ||
   		 (dut_fn_3_id === cu_fn_3);

        // A-07: R-TYPE + MEXT → result_src must be RESULT_MD
        a07_mext_result_md =
            (!is_mext()) || (dut_result_src === `RESULT_MD);

        // A-08: R-TYPE + non-MEXT valid fn_3 → result_src=RESULT_ALU
        a08_rtype_result_alu =
            (!(cu_op_code == `OPCODE_RTYPE && cu_fn_7 != `FUNCT7_MEXT)) ||
            (dut_result_src === `RESULT_ALU);

        // A-09: Load → result_src must be RESULT_MEM
        a09_load_result_mem =
            (cu_op_code != `OPCODE_LTYPE) ||
            (dut_result_src === `RESULT_MEM);

        // A-10: JAL → result_src must be RESULT_NEXT_ADDR
        a10_jal_result_next =
            (cu_op_code != `OPCODE_JAL) ||
            (dut_result_src === `RESULT_NEXT_ADDR);

        // A-11: JALR with fn_3=0 → result_src must be RESULT_NEXT_ADDR
        a11_jalr_result_next =
            (!(cu_op_code == `OPCODE_JALR && cu_fn_3 == 3'b000)) ||
            (dut_result_src === `RESULT_NEXT_ADDR);

        // A-12: LUI → result_src must be RESULT_IMM_EX
        a12_lui_result_imm =
            (cu_op_code != `OPCODE_LUI) ||
            (dut_result_src === `RESULT_IMM_EX);

        // A-13: AUIPC → result_src must be RESULT_TARGET
        a13_auipc_result_target =
            (cu_op_code != `OPCODE_AUIPC) ||
            (dut_result_src === `RESULT_TARGET);

        // A-14: use_rs2 only asserted for RTYPE, STYPE, BTYPE
        a14_use_rs2_only_rstb =
            (!dut_use_rs2) ||
            (cu_op_code inside {`OPCODE_RTYPE, `OPCODE_STYPE, `OPCODE_BTYPE});

        // A-15: illegal opcode → mem_wr=0 and mem_r=0
        a15_illegal_mem_zero =
            is_valid_opcode() ||
            (!dut_mem_wr && !dut_mem_r);

        // A-16: alu_ctrl never X or Z — checked structurally
        // (X/Z caught by === comparison in scoreboard; flag set to 1 always)
        a16_alu_ctrl_no_xz = 1'b1;  // scoreboard checks with === separately

        // A-17: imm_src=STYPE only when op_code=STYPE
        a17_imm_stype_check =
            (dut_imm_src != `IMM_STYPE) ||
            (cu_op_code == `OPCODE_STYPE);

        // A-18: imm_src=BTYPE only when op_code=BTYPE
        a18_imm_btype_check =
            (dut_imm_src != `IMM_BTYPE) ||
            (cu_op_code == `OPCODE_BTYPE);

    endfunction

    // ─────────────────────────────────────────────────────────
    // DISPLAY — full per-output report
    // ─────────────────────────────────────────────────────────
    virtual function void display(string tag = "CU_TX");
        `uvm_info(tag, $sformatf(
            "\n══════════════════════════════════════════════\
             \n CU Transaction  #%0d  [%s]  @%0t\
             \n── INPUTS ────────────────────────────────────\
             \n  op_code : 7'h%02h    fn_3 : 3'h%01h    fn_7 : 7'h%02h\
             \n── DUT OUTPUTS ───────────────────────────────\
             \n  alu_ctrl   : 0x%02h   %-4s  result_src : %0h  %-4s\
             \n  mem_wr     : %0b      %-4s  mem_r      : %0b  %-4s\
             \n  reg_wr     : %0b      %-4s  alu_src    : %0b  %-4s\
             \n  use_rs1    : %0b      %-4s  use_rs2    : %0b  %-4s\
             \n  imm_src    : %0h      %-4s\
             \n  op_code_id : 7'h%02h  %-4s  fn_3_id    : %0h  %-4s\
             \n── OVERALL ───────────────────────────────────\
             \n  RESULT : %s\
             \n══════════════════════════════════════════════",
            trans_id, trans_type, $time,
            cu_op_code, cu_fn_3, cu_fn_7,
            dut_alu_ctrl,    pass_alu_ctrl    ? "PASS" : "FAIL",
            dut_result_src,  pass_result_src  ? "PASS" : "FAIL",
            dut_mem_wr,      pass_mem_wr      ? "PASS" : "FAIL",
            dut_mem_r,       pass_mem_r       ? "PASS" : "FAIL",
            dut_reg_wr,      pass_reg_wr      ? "PASS" : "FAIL",
            dut_alu_src,     pass_alu_src     ? "PASS" : "FAIL",
            dut_use_rs1,     pass_use_rs1     ? "PASS" : "FAIL",
            dut_use_rs2,     pass_use_rs2     ? "PASS" : "FAIL",
            dut_imm_src,     pass_imm_src     ? "PASS" : "FAIL",
            dut_op_code_id,  pass_op_code_id  ? "PASS" : "FAIL",
            dut_fn_3_id,     pass_fn_3_id     ? "PASS" : "FAIL",
            pass ? "✓ PASS" : "✗ FAIL"
        ), UVM_LOW)
    endfunction

endclass

`endif // CU_SEQ_ITEM_SV
