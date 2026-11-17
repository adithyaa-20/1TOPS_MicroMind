`ifndef CU_SCOREBOARD_SV
`define CU_SCOREBOARD_SV

// ============================================================
// FILE    : cu_scoreboard.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : Implements the full golden reference model for the
//           ControlUnit. For every monitor transaction:
//             1. Calls golden_model() to compute all 11
//                expected output fields independently of RTL.
//             2. Calls check_all_outputs() on the item to
//                compare each field and set per-signal pass flags.
//             3. Calls eval_assertions() to evaluate A-01..A-18.
//             4. Reports per-signal mismatches with full context.
//
//  Overrides:
//    golden_model() — mirrors RTL if-else / case logic exactly
//                     but is written as an independent reference
// ============================================================

class cu_scoreboard extends riscv_base_scoreboard #(cu_seq_item);

    `uvm_component_utils(cu_scoreboard)

    // Per-signal mismatch counters
    int unsigned fail_alu_ctrl;
    int unsigned fail_result_src;
    int unsigned fail_mem_wr;
    int unsigned fail_mem_r;
    int unsigned fail_reg_wr;
    int unsigned fail_alu_src;
    int unsigned fail_use_rs1;
    int unsigned fail_use_rs2;
    int unsigned fail_imm_src;
    int unsigned fail_op_code_id;
    int unsigned fail_fn_3_id;

    // Assertion failure counters
    int unsigned assert_fail_count;

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "cu_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
        fail_alu_ctrl   = 0;  fail_result_src = 0;
        fail_mem_wr     = 0;  fail_mem_r      = 0;
        fail_reg_wr     = 0;  fail_alu_src    = 0;
        fail_use_rs1    = 0;  fail_use_rs2    = 0;
        fail_imm_src    = 0;  fail_op_code_id = 0;
        fail_fn_3_id    = 0;  assert_fail_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — override to add per-signal + assertion checks
    // ─────────────────────────────────────────────────────────
    task run_phase(uvm_phase phase);
        cu_seq_item tx;
        forever begin
            wait (txQ.size() != 0);
            tx = txQ.pop_front();

            if (tx.trans_type == "UNDEFINED" ||
                tx.trans_type == "CU_UNDEF") begin
                skip_count++;
                continue;
            end

            // 1. Compute all expected values via golden model
            compute_all_expected(tx);

            // 2. Compare each signal, set pass flags
            tx.check_all_outputs();
            total_count++;

            if (tx.pass) begin
                pass_count++;
            end else begin
                fail_count++;
                report_mismatch(tx);
            end

            // 3. Evaluate structural assertions A-01..A-18
            tx.eval_assertions();
            check_assertions(tx);
        end
    endtask

    // ─────────────────────────────────────────────────────────
    // COMPUTE_ALL_EXPECTED — run golden model and populate
    //   all exp_* fields of the transaction in-place.
    // ─────────────────────────────────────────────────────────
    function void compute_all_expected(cu_seq_item tx);
        // Call the golden model function for the primary check
        // (base class uses tx.expected; we also populate exp_*)
        tx.expected = {26'd0, golden_model(tx)};
    endfunction

    // ─────────────────────────────────────────────────────────
    // GOLDEN_MODEL — independent reference implementation.
    // Mirrors ControlUnit.v logic but is written separately.
    // Returns the expected alu_ctrl (base class compatible).
    // All other exp_* fields are set as side-effects.
    //
    // Review note: This function must be reviewed against the
    // final RTL by the design engineer before sign-off.
    // ─────────────────────────────────────────────────────────
    virtual function bit [`DATA_WIDTH-1:0] golden_model(cu_seq_item tx);

        // ── DEFAULTS (must match RTL always@(*) defaults) ────
        tx.exp_mem_wr     = 1'b0;
        tx.exp_mem_r      = 1'b0;
        tx.exp_alu_src    = 1'b0;
        tx.exp_reg_wr     = 1'b0;
        tx.exp_imm_src    = `IMM_ITYPE;
        tx.exp_alu_ctrl   = `ALU_DEFAULT;
        tx.exp_result_src = `RESULT_ALU;
        tx.exp_use_rs1    = 1'b0;
        tx.exp_use_rs2    = 1'b0;
        tx.exp_op_code_id = `OPCODE_DEFAULT;
        tx.exp_fn_3_id    = `FUNCT3_0;

        case (tx.cu_op_code)

            // ─────────────────────────────────────────────────
            // R-TYPE (incl. M-extension when fn_7=MEXT)
            // ─────────────────────────────────────────────────
            `OPCODE_RTYPE: begin
                tx.exp_reg_wr     = 1'b1;
                tx.exp_alu_src    = 1'b0;
                tx.exp_use_rs1    = 1'b1;
                tx.exp_use_rs2    = 1'b1;
                tx.exp_op_code_id = tx.cu_op_code;
                tx.exp_fn_3_id    = tx.cu_fn_3;

                case (tx.cu_fn_3)
                    `FUNCT3_0: begin
                        case (tx.cu_fn_7)
                            `FUNCT7_NORMAL: begin tx.exp_alu_ctrl=`ALU_ADD;  tx.exp_result_src=`RESULT_ALU; end
                            `FUNCT7_MEXT:   begin tx.exp_alu_ctrl=`ALU_MUL;  tx.exp_result_src=`RESULT_MD;  end
                            `FUNCT7_ALT:    begin tx.exp_alu_ctrl=`ALU_SUB;  tx.exp_result_src=`RESULT_ALU; end
                            default:        begin tx.exp_alu_ctrl=`ALU_DEFAULT; tx.exp_result_src=`RESULT_ALU; end
                        endcase
                    end
                    `FUNCT3_1: begin
                        case (tx.cu_fn_7)
                            `FUNCT7_NORMAL: begin tx.exp_alu_ctrl=`ALU_SLL;  tx.exp_result_src=`RESULT_ALU; end
                            `FUNCT7_MEXT:   begin tx.exp_alu_ctrl=`ALU_MULH; tx.exp_result_src=`RESULT_MD;  end
                            default:        begin tx.exp_alu_ctrl=`ALU_DEFAULT; tx.exp_result_src=`RESULT_ALU; end
                        endcase
                    end
                    `FUNCT3_2: begin
                        case (tx.cu_fn_7)
                            `FUNCT7_NORMAL: begin tx.exp_alu_ctrl=`ALU_SLT;   tx.exp_result_src=`RESULT_ALU; end
                            `FUNCT7_MEXT:   begin tx.exp_alu_ctrl=`ALU_MULSU; tx.exp_result_src=`RESULT_MD;  end
                            default:        begin tx.exp_alu_ctrl=`ALU_DEFAULT; tx.exp_result_src=`RESULT_ALU; end
                        endcase
                    end
                    `FUNCT3_3: begin
                        case (tx.cu_fn_7)
                            `FUNCT7_NORMAL: begin tx.exp_alu_ctrl=`ALU_SLTU; tx.exp_result_src=`RESULT_ALU; end
                            `FUNCT7_MEXT:   begin tx.exp_alu_ctrl=`ALU_MULU; tx.exp_result_src=`RESULT_MD;  end
                            default:        begin tx.exp_alu_ctrl=`ALU_DEFAULT; tx.exp_result_src=`RESULT_ALU; end
                        endcase
                    end
                    `FUNCT3_4: begin
                        case (tx.cu_fn_7)
                            `FUNCT7_NORMAL: begin tx.exp_alu_ctrl=`ALU_XOR; tx.exp_result_src=`RESULT_ALU; end
                            `FUNCT7_MEXT:   begin tx.exp_alu_ctrl=`ALU_DIV; tx.exp_result_src=`RESULT_MD;  end
                            default:        begin tx.exp_alu_ctrl=`ALU_DEFAULT; tx.exp_result_src=`RESULT_ALU; end
                        endcase
                    end
                    `FUNCT3_5: begin
                        case (tx.cu_fn_7)
                            `FUNCT7_NORMAL: begin tx.exp_alu_ctrl=`ALU_SRL;  tx.exp_result_src=`RESULT_ALU; end
                            `FUNCT7_MEXT:   begin tx.exp_alu_ctrl=`ALU_DIVU; tx.exp_result_src=`RESULT_MD;  end
                            `FUNCT7_ALT:    begin tx.exp_alu_ctrl=`ALU_SRA;  tx.exp_result_src=`RESULT_ALU; end
                            default:        begin tx.exp_alu_ctrl=`ALU_DEFAULT; tx.exp_result_src=`RESULT_ALU; end
                        endcase
                    end
                    `FUNCT3_6: begin
                        case (tx.cu_fn_7)
                            `FUNCT7_NORMAL: begin tx.exp_alu_ctrl=`ALU_OR;  tx.exp_result_src=`RESULT_ALU; end
                            `FUNCT7_MEXT:   begin tx.exp_alu_ctrl=`ALU_REM; tx.exp_result_src=`RESULT_MD;  end
                            default:        begin tx.exp_alu_ctrl=`ALU_DEFAULT; tx.exp_result_src=`RESULT_ALU; end
                        endcase
                    end
                    `FUNCT3_7: begin
                        case (tx.cu_fn_7)
                            `FUNCT7_NORMAL: begin tx.exp_alu_ctrl=`ALU_AND;  tx.exp_result_src=`RESULT_ALU; end
                            `FUNCT7_MEXT:   begin tx.exp_alu_ctrl=`ALU_REMU; tx.exp_result_src=`RESULT_MD;  end
                            default:        begin tx.exp_alu_ctrl=`ALU_DEFAULT; tx.exp_result_src=`RESULT_ALU; end
                        endcase
                    end
                    default: begin
                        tx.exp_alu_ctrl   = `ALU_DEFAULT;
                        tx.exp_result_src = `RESULT_ALU;
                    end
                endcase
            end

            // ─────────────────────────────────────────────────
            // I-TYPE (ALU immediate)
            // ─────────────────────────────────────────────────
            `OPCODE_ITYPE: begin
                tx.exp_reg_wr     = 1'b1;
                tx.exp_alu_src    = 1'b1;
                tx.exp_use_rs1    = 1'b1;
                tx.exp_imm_src    = `IMM_ITYPE;
                tx.exp_result_src = `RESULT_ALU;
                tx.exp_op_code_id = tx.cu_op_code;
                tx.exp_fn_3_id    = tx.cu_fn_3;
                case (tx.cu_fn_3)
                    `FUNCT3_0: tx.exp_alu_ctrl = `ALU_ADDI;
                    `FUNCT3_1: tx.exp_alu_ctrl = `ALU_SLLI;
                    `FUNCT3_2: tx.exp_alu_ctrl = `ALU_SLTI;
                    `FUNCT3_3: tx.exp_alu_ctrl = `ALU_SLTIU;
                    `FUNCT3_4: tx.exp_alu_ctrl = `ALU_XORI;
                    `FUNCT3_5: begin
                        case (tx.cu_fn_7)
                            `FUNCT7_NORMAL: tx.exp_alu_ctrl = `ALU_SRLI;
                            `FUNCT7_ALT:    tx.exp_alu_ctrl = `ALU_SRAI;
                            default:        tx.exp_alu_ctrl = `ALU_DEFAULT;
                        endcase
                    end
                    `FUNCT3_6: tx.exp_alu_ctrl = `ALU_ORI;
                    `FUNCT3_7: tx.exp_alu_ctrl = `ALU_ANDI;
                    default:   tx.exp_alu_ctrl = `ALU_DEFAULT;
                endcase
            end

            // ─────────────────────────────────────────────────
            // LOAD
            // ─────────────────────────────────────────────────
            `OPCODE_LTYPE: begin
                tx.exp_reg_wr     = 1'b1;
                tx.exp_mem_r      = 1'b1;
                tx.exp_alu_src    = 1'b1;
                tx.exp_use_rs1    = 1'b1;
                tx.exp_imm_src    = `IMM_ITYPE;
                tx.exp_result_src = `RESULT_MEM;
                tx.exp_op_code_id = tx.cu_op_code;
                tx.exp_fn_3_id    = tx.cu_fn_3;
                case (tx.cu_fn_3)
                    `FUNCT3_0: tx.exp_alu_ctrl = `ALU_LB;
                    `FUNCT3_1: tx.exp_alu_ctrl = `ALU_LH;
                    `FUNCT3_2: tx.exp_alu_ctrl = `ALU_LW;
                    `FUNCT3_4: tx.exp_alu_ctrl = `ALU_LBU;
                    `FUNCT3_5: tx.exp_alu_ctrl = `ALU_LHU;
                    default:   tx.exp_alu_ctrl = `ALU_DEFAULT;
                endcase
            end

            // ─────────────────────────────────────────────────
            // STORE
            // ─────────────────────────────────────────────────
            `OPCODE_STYPE: begin
                tx.exp_mem_wr     = 1'b1;
                tx.exp_alu_src    = 1'b1;
                tx.exp_use_rs1    = 1'b1;
                tx.exp_use_rs2    = 1'b1;
                tx.exp_imm_src    = `IMM_STYPE;
                tx.exp_op_code_id = tx.cu_op_code;
                tx.exp_fn_3_id    = tx.cu_fn_3;
                case (tx.cu_fn_3)
                    `FUNCT3_0: tx.exp_alu_ctrl = `ALU_SB;
                    `FUNCT3_1: tx.exp_alu_ctrl = `ALU_SH;
                    `FUNCT3_2: tx.exp_alu_ctrl = `ALU_SW;
                    default:   tx.exp_alu_ctrl = `ALU_DEFAULT;
                endcase
            end

            // ─────────────────────────────────────────────────
            // BRANCH
            // ─────────────────────────────────────────────────
            `OPCODE_BTYPE: begin
                tx.exp_alu_src    = 1'b0;
                tx.exp_use_rs1    = 1'b1;
                tx.exp_use_rs2    = 1'b1;
                tx.exp_imm_src    = `IMM_BTYPE;
                tx.exp_result_src = `RESULT_ALU;   // RTL does not override
                tx.exp_op_code_id = tx.cu_op_code;
                tx.exp_fn_3_id    = tx.cu_fn_3;
                case (tx.cu_fn_3)
                    `FUNCT3_0: tx.exp_alu_ctrl = `ALU_BEQ;
                    `FUNCT3_1: tx.exp_alu_ctrl = `ALU_BNE;
                    `FUNCT3_4: tx.exp_alu_ctrl = `ALU_BLT;
                    `FUNCT3_5: tx.exp_alu_ctrl = `ALU_BGE;
                    `FUNCT3_6: tx.exp_alu_ctrl = `ALU_BLTU;
                    `FUNCT3_7: tx.exp_alu_ctrl = `ALU_BGEU;
                    default:   tx.exp_alu_ctrl = `ALU_DEFAULT;
                endcase
            end

            // ─────────────────────────────────────────────────
            // LUI
            // ─────────────────────────────────────────────────
            `OPCODE_LUI: begin
                tx.exp_reg_wr     = 1'b1;
                tx.exp_imm_src    = `IMM_LUI;
                tx.exp_result_src = `RESULT_IMM_EX;
                tx.exp_op_code_id = tx.cu_op_code;
            end

            // ─────────────────────────────────────────────────
            // AUIPC
            // ─────────────────────────────────────────────────
            `OPCODE_AUIPC: begin
                tx.exp_reg_wr     = 1'b1;
                tx.exp_imm_src    = `IMM_AUIPC;
                tx.exp_result_src = `RESULT_TARGET;
                tx.exp_op_code_id = tx.cu_op_code;
            end

            // ─────────────────────────────────────────────────
            // JAL
            // ─────────────────────────────────────────────────
            `OPCODE_JAL: begin
                tx.exp_reg_wr     = 1'b1;
                tx.exp_imm_src    = `IMM_JAL;
                tx.exp_result_src = `RESULT_NEXT_ADDR;
                tx.exp_op_code_id = tx.cu_op_code;
            end

            // ─────────────────────────────────────────────────
            // JALR — only fn_3=0 activates decode
            // ─────────────────────────────────────────────────
            `OPCODE_JALR: begin
                if (tx.cu_fn_3 == `FUNCT3_0) begin
                    tx.exp_reg_wr     = 1'b1;
                    tx.exp_alu_src    = 1'b1;
                    tx.exp_use_rs1    = 1'b1;
                    tx.exp_imm_src    = `IMM_JALR;
                    tx.exp_result_src = `RESULT_NEXT_ADDR;
                    tx.exp_op_code_id = tx.cu_op_code;
                    tx.exp_fn_3_id    = tx.cu_fn_3;
                    tx.exp_alu_ctrl   = `ALU_JALR;
                end
                // fn_3 != 0 → all stay at defaults (no decode)
            end

            // ─────────────────────────────────────────────────
            // FENCE / FENCE.I (MISC-MEM) — architectural NOP.
            // Mirrors RTL: only op_code_id/fn_3_id pass through,
            // every other signal stays at the top-of-block default.
            // ─────────────────────────────────────────────────
            `OPCODE_FENCE: begin
                tx.exp_op_code_id = tx.cu_op_code;
                tx.exp_fn_3_id    = tx.cu_fn_3;
            end

            // ─────────────────────────────────────────────────
            // ILLEGAL / UNDEFINED opcode → all defaults
            // ─────────────────────────────────────────────────
            default: begin
                // All fields already set to defaults above
            end
	    // ─────────────────────────────────────────────────
	    // SYSTEM (CSR / ecall / ebreak / mret)
	    // Mirrors RTL: op_code_id/fn_3_id always pass through.
	    // ─────────────────────────────────────────────────
	    `OPCODE_SYSTEM: begin
		    tx.exp_op_code_id = tx.cu_op_code;
		    tx.exp_fn_3_id    = tx.cu_fn_3;

		    // CSRRW / CSRRS / CSRRC (register source)
		    if (tx.cu_fn_3 inside {`FUNCT3_1, `FUNCT3_2, `FUNCT3_3}) begin
			        tx.exp_reg_wr     = 1'b1;
			        tx.exp_use_rs1    = 1'b1;
        			tx.exp_result_src = `RESULT_CSR;
    		    end
   		    // CSRRWI / CSRRSI / CSRRCI (zimm source, no rs1 use)
  		    else if (tx.cu_fn_3 inside {`FUNCT3_5, `FUNCT3_6, `FUNCT3_7}) begin
  			        tx.exp_reg_wr     = 1'b1;
          			tx.exp_use_rs1    = 1'b0;
          			tx.exp_result_src = `RESULT_CSR;
    		    end
    			// fn_3 = 0 (ecall/ebreak/mret) and fn_3 = 4 (reserved):
    			// no writeback, everything else at default
	    end
        endcase

        return {26'd0, tx.exp_alu_ctrl};

    endfunction

    // ─────────────────────────────────────────────────────────
    // CHECK_ASSERTIONS — verify A-01..A-18 flags
    // ─────────────────────────────────────────────────────────
    function void check_assertions(cu_seq_item tx);
        if (!tx.a01_reg_wr_store_branch)
            report_assert_fail("A-01", "reg_wr=1 for Store/Branch", tx);
        if (!tx.a02_mem_mutex)
            report_assert_fail("A-02", "mem_wr & mem_r both HIGH", tx);
        if (!tx.a03_mem_wr_no_reg_wr)
            report_assert_fail("A-03", "mem_wr=1 with reg_wr=1", tx);
        if (!tx.a04_mem_r_no_mem_wr)
            report_assert_fail("A-04", "mem_r=1 with mem_wr=1", tx);
        if (!tx.a05_op_code_id_pass)
            report_assert_fail("A-05", "op_code_id mismatch", tx);
        if (!tx.a06_fn_3_id_pass)
            report_assert_fail("A-06", "fn_3_id mismatch", tx);
        if (!tx.a07_mext_result_md)
            report_assert_fail("A-07", "M-ext result_src != RESULT_MD", tx);
        if (!tx.a08_rtype_result_alu)
            report_assert_fail("A-08", "R-type non-MEXT result_src != RESULT_ALU", tx);
        if (!tx.a09_load_result_mem)
            report_assert_fail("A-09", "Load result_src != RESULT_MEM", tx);
        if (!tx.a10_jal_result_next)
            report_assert_fail("A-10", "JAL result_src != RESULT_NEXT_ADDR", tx);
        if (!tx.a11_jalr_result_next)
            report_assert_fail("A-11", "JALR fn_3=0 result_src != RESULT_NEXT_ADDR", tx);
        if (!tx.a12_lui_result_imm)
            report_assert_fail("A-12", "LUI result_src != RESULT_IMM_EX", tx);
        if (!tx.a13_auipc_result_target)
            report_assert_fail("A-13", "AUIPC result_src != RESULT_TARGET", tx);
        if (!tx.a14_use_rs2_only_rstb)
            report_assert_fail("A-14", "use_rs2=1 for non-RTYPE/STYPE/BTYPE", tx);
        if (!tx.a15_illegal_mem_zero)
            report_assert_fail("A-15", "Illegal opcode asserts mem_wr or mem_r", tx);
        if (!tx.a16_alu_ctrl_no_xz)
            report_assert_fail("A-16", "alu_ctrl has X/Z value", tx);
        if (!tx.a17_imm_stype_check)
            report_assert_fail("A-17", "imm_src=STYPE on non-STORE instruction", tx);
        if (!tx.a18_imm_btype_check)
            report_assert_fail("A-18", "imm_src=BTYPE on non-BRANCH instruction", tx);
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT_MISMATCH — detailed per-signal error message
    // ─────────────────────────────────────────────────────────
    function void report_mismatch(cu_seq_item tx);
        if (!tx.pass_alu_ctrl)   begin fail_alu_ctrl++;
            `uvm_error("SBD_FAIL", $sformatf(
                "alu_ctrl   MISMATCH | tx#%0d [%s] | op=7'h%02h f3=%0h f7=7'h%02h | DUT=0x%02h EXP=0x%02h",
                tx.trans_id, tx.trans_type, tx.cu_op_code, tx.cu_fn_3, tx.cu_fn_7,
                tx.dut_alu_ctrl, tx.exp_alu_ctrl))
        end
        if (!tx.pass_result_src) begin fail_result_src++;
            `uvm_error("SBD_FAIL", $sformatf(
                "result_src MISMATCH | tx#%0d [%s] | op=7'h%02h | DUT=%0h EXP=%0h",
                tx.trans_id, tx.trans_type, tx.cu_op_code, tx.dut_result_src, tx.exp_result_src))
        end
        if (!tx.pass_mem_wr)     begin fail_mem_wr++;
            `uvm_error("SBD_FAIL", $sformatf(
                "mem_wr     MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_mem_wr, tx.exp_mem_wr))
        end
        if (!tx.pass_mem_r)      begin fail_mem_r++;
            `uvm_error("SBD_FAIL", $sformatf(
                "mem_r      MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_mem_r, tx.exp_mem_r))
        end
        if (!tx.pass_reg_wr)     begin fail_reg_wr++;
            `uvm_error("SBD_FAIL", $sformatf(
                "reg_wr     MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_reg_wr, tx.exp_reg_wr))
        end
        if (!tx.pass_alu_src)    begin fail_alu_src++;
            `uvm_error("SBD_FAIL", $sformatf(
                "alu_src    MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_alu_src, tx.exp_alu_src))
        end
        if (!tx.pass_use_rs1)    begin fail_use_rs1++;
            `uvm_error("SBD_FAIL", $sformatf(
                "use_rs1    MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_use_rs1, tx.exp_use_rs1))
        end
        if (!tx.pass_use_rs2)    begin fail_use_rs2++;
            `uvm_error("SBD_FAIL", $sformatf(
                "use_rs2    MISMATCH | tx#%0d [%s] | DUT=%0b EXP=%0b",
                tx.trans_id, tx.trans_type, tx.dut_use_rs2, tx.exp_use_rs2))
        end
        if (!tx.pass_imm_src)    begin fail_imm_src++;
            `uvm_error("SBD_FAIL", $sformatf(
                "imm_src    MISMATCH | tx#%0d [%s] | DUT=%0h EXP=%0h",
                tx.trans_id, tx.trans_type, tx.dut_imm_src, tx.exp_imm_src))
        end
        if (!tx.pass_op_code_id) begin fail_op_code_id++;
            `uvm_error("SBD_FAIL", $sformatf(
                "op_code_id MISMATCH | tx#%0d [%s] | DUT=7'h%02h EXP=7'h%02h",
                tx.trans_id, tx.trans_type, tx.dut_op_code_id, tx.exp_op_code_id))
        end
        if (!tx.pass_fn_3_id)    begin fail_fn_3_id++;
            `uvm_error("SBD_FAIL", $sformatf(
                "fn_3_id    MISMATCH | tx#%0d [%s] | DUT=%0h EXP=%0h",
                tx.trans_id, tx.trans_type, tx.dut_fn_3_id, tx.exp_fn_3_id))
        end
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT_ASSERT_FAIL
    // ─────────────────────────────────────────────────────────
    function void report_assert_fail(string aid, string msg, cu_seq_item tx);
        assert_fail_count++;
        `uvm_error("ASSERT_FAIL", $sformatf(
            "%s: %s | op=7'h%02h fn_3=%0h fn_7=7'h%02h",
            aid, msg, tx.cu_op_code, tx.cu_fn_3, tx.cu_fn_7))
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE — extended per-signal breakdown
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        string result_str = (fail_count == 0 && assert_fail_count == 0)
                            ? "PASSED" : "FAILED";
        `uvm_info("SBD_REPORT", $sformatf(
            "\n╔══════════════════════════════════════════════╗\
             \n║  CONTROL UNIT SCOREBOARD REPORT : %-8s   ║\
             \n╠══════════════════════════════════════════════╣\
             \n║  Total Transactions : %-6d                 ║\
             \n║  PASS               : %-6d                 ║\
             \n║  FAIL               : %-6d                 ║\
             \n║  SKIPPED            : %-6d                 ║\
             \n╠══════════════════════════════════════════════╣\
             \n║  Per-signal fail counts:                     ║\
             \n║    alu_ctrl   : %-6d                        ║\
             \n║    result_src : %-6d                        ║\
             \n║    mem_wr     : %-6d                        ║\
             \n║    mem_r      : %-6d                        ║\
             \n║    reg_wr     : %-6d                        ║\
             \n║    alu_src    : %-6d                        ║\
             \n║    use_rs1    : %-6d                        ║\
             \n║    use_rs2    : %-6d                        ║\
             \n║    imm_src    : %-6d                        ║\
             \n║    op_code_id : %-6d                        ║\
             \n║    fn_3_id    : %-6d                        ║\
             \n╠══════════════════════════════════════════════╣\
             \n║  Assertion failures : %-6d                 ║\
             \n╚══════════════════════════════════════════════╝",
            result_str,
            total_count, pass_count, fail_count, skip_count,
            fail_alu_ctrl, fail_result_src, fail_mem_wr,
            fail_mem_r, fail_reg_wr, fail_alu_src,
            fail_use_rs1, fail_use_rs2, fail_imm_src,
            fail_op_code_id, fail_fn_3_id,
            assert_fail_count
        ), UVM_LOW)
    endfunction

endclass : cu_scoreboard

`endif // CU_SCOREBOARD_SV
