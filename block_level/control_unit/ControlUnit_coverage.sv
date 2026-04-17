`ifndef CU_COVERAGE_SV
`define CU_COVERAGE_SV

// ============================================================
// FILE    : cu_coverage.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : Functional coverage for the Control Unit.
//           Implements covergroups CG-01 through CG-10 as
//           defined in the verification plan Section 7.
//
//  CG-01  op_code distribution         — all 9 valid opcodes
//  CG-02  R-type fn_3 × fn_7 cross     — every opcode/fn_3/fn_7 combo
//  CG-03  I-type fn_3 distribution     — all 8 funct3 values
//  CG-04  Load width coverage          — LB LH LW LBU LHU
//  CG-05  Store width coverage         — SB SH SW
//  CG-06  Branch condition coverage    — all 6 branch types
//  CG-07  M-extension fn_3 coverage    — all 8 M-ext ops
//  CG-08  Control signal combinations  — key signal combinations
//  CG-09  Illegal opcode coverage      — at least some illegal values
//  CG-10  JALR fn_3 coverage           — fn_3=0 (valid) and fn_3!=0
// ============================================================

class cu_coverage extends riscv_base_coverage #(cu_seq_item);

    `uvm_component_utils(cu_coverage)

    // ─────────────────────────────────────────────────────────
    // CG-01 — Opcode distribution
    // Goal: all 9 valid opcodes hit at least once, plus
    //       an "illegal" bucket for undefined op_code values
    // ─────────────────────────────────────────────────────────
    covergroup cg_opcode;
        cp_opc: coverpoint tx.cu_op_code {
            bins rtype  = {`OPCODE_RTYPE};
            bins itype  = {`OPCODE_ITYPE};
            bins ltype  = {`OPCODE_LTYPE};
            bins stype  = {`OPCODE_STYPE};
            bins btype  = {`OPCODE_BTYPE};
            bins jal    = {`OPCODE_JAL};
            bins jalr   = {`OPCODE_JALR};
            bins lui    = {`OPCODE_LUI};
            bins auipc  = {`OPCODE_AUIPC};
            bins illegal = default;
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-02 — R-type fn_3 × fn_7 cross coverage
    // Every (fn_3, fn_7) pair for R-TYPE, including M-ext
    // ─────────────────────────────────────────────────────────
    covergroup cg_rtype_fn3_fn7;
        cp_fn3: coverpoint tx.cu_fn_3 {
            bins f3_0 = {3'b000}; bins f3_1 = {3'b001};
            bins f3_2 = {3'b010}; bins f3_3 = {3'b011};
            bins f3_4 = {3'b100}; bins f3_5 = {3'b101};
            bins f3_6 = {3'b110}; bins f3_7 = {3'b111};
        }
        cp_fn7: coverpoint tx.cu_fn_7 {
            bins normal = {`FUNCT7_NORMAL};
            bins mext   = {`FUNCT7_MEXT};
            bins alt    = {`FUNCT7_ALT};
            bins other  = default;
        }
        cx_fn3_fn7: cross cp_fn3, cp_fn7 {
            // Restrict cross to R-TYPE only (guard in sample)
            ignore_bins non_rtype_trans = binsof(cp_fn7.other);
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-03 — I-type fn_3 distribution
    // ─────────────────────────────────────────────────────────
    covergroup cg_itype_fn3;
        cp_fn3: coverpoint tx.cu_fn_3 {
            bins addi  = {3'b000};
            bins slli  = {3'b001};
            bins slti  = {3'b010};
            bins sltiu = {3'b011};
            bins xori  = {3'b100};
            bins srli_srai = {3'b101};
            bins ori   = {3'b110};
            bins andi  = {3'b111};
        }
        // SRLI vs SRAI disambiguation via fn_7
        cp_fn7_shift: coverpoint tx.cu_fn_7 {
            bins srli = {`FUNCT7_NORMAL};
            bins srai = {`FUNCT7_ALT};
            bins bad  = default;
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-04 — Load width coverage
    // ─────────────────────────────────────────────────────────
    covergroup cg_load_width;
        cp_lw: coverpoint tx.cu_fn_3 {
            bins lb  = {3'b000};
            bins lh  = {3'b001};
            bins lw  = {3'b010};
            bins lbu = {3'b100};
            bins lhu = {3'b101};
            bins undef = default;
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-05 — Store width coverage
    // ─────────────────────────────────────────────────────────
    covergroup cg_store_width;
        cp_sw: coverpoint tx.cu_fn_3 {
            bins sb   = {3'b000};
            bins sh   = {3'b001};
            bins sw   = {3'b010};
            bins undef = default;
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-06 — Branch condition coverage
    // ─────────────────────────────────────────────────────────
    covergroup cg_branch_cond;
        cp_br: coverpoint tx.cu_fn_3 {
            bins beq  = {3'b000};
            bins bne  = {3'b001};
            bins blt  = {3'b100};
            bins bge  = {3'b101};
            bins bltu = {3'b110};
            bins bgeu = {3'b111};
            bins undef = default;
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-07 — M-extension operation coverage
    // All 8 operations: MUL/MULH/MULHSU/MULHU/DIV/DIVU/REM/REMU
    // ─────────────────────────────────────────────────────────
    covergroup cg_mext_ops;
        cp_mext_fn3: coverpoint tx.cu_fn_3 {
            bins mul    = {3'b000};  // MUL
            bins mulh   = {3'b001};  // MULH
            bins mulhsu = {3'b010};  // MULHSU
            bins mulhu  = {3'b011};  // MULHU
            bins div    = {3'b100};  // DIV
            bins divu   = {3'b101};  // DIVU
            bins rem    = {3'b110};  // REM
            bins remu   = {3'b111};  // REMU
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-08 — Key control signal combinations
    // Checks important output signal co-activity patterns
    // ─────────────────────────────────────────────────────────
    covergroup cg_ctrl_signals;
        // mem_wr must only be HIGH on stores
        cp_mem_wr: coverpoint tx.dut_mem_wr {
            bins asserted   = {1'b1};
            bins deasserted = {1'b0};
        }
        // mem_r must only be HIGH on loads
        cp_mem_r: coverpoint tx.dut_mem_r {
            bins asserted   = {1'b1};
            bins deasserted = {1'b0};
        }
        // reg_wr coverage
        cp_reg_wr: coverpoint tx.dut_reg_wr {
            bins asserted   = {1'b1};
            bins deasserted = {1'b0};
        }
        // alu_src: 0=register, 1=immediate
        cp_alu_src: coverpoint tx.dut_alu_src {
            bins reg_src = {1'b0};
            bins imm_src = {1'b1};
        }
        // result_src all legal values
        cp_result_src: coverpoint tx.dut_result_src {
            bins alu       = {`RESULT_ALU};
            bins mem       = {`RESULT_MEM};
            bins next_addr = {`RESULT_NEXT_ADDR};
            bins target    = {`RESULT_TARGET};
            bins imm_ex    = {`RESULT_IMM_EX};
            bins md        = {`RESULT_MD};
        }
        // mutex: mem_wr and mem_r never both 1
        cx_mem_mutex: cross cp_mem_wr, cp_mem_r {
            illegal_bins both_high = binsof(cp_mem_wr.asserted) &&
                                     binsof(cp_mem_r.asserted);
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-09 — Illegal opcode coverage
    // At least 4 different illegal opcodes exercised
    // ─────────────────────────────────────────────────────────
    covergroup cg_illegal_opc;
        cp_ill: coverpoint tx.cu_op_code {
            // Sample bucket for "any illegal opcode" (default)
            bins illegal_range = default;
            // A few specific illegal values
            bins ill_01 = {7'h01};
            bins ill_08 = {7'h08};
            bins ill_10 = {7'h10};
            bins ill_7e = {7'h7E};
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-10 — JALR fn_3 coverage
    // fn_3=0 → full decode; fn_3!=0 → all outputs default
    // ─────────────────────────────────────────────────────────
    covergroup cg_jalr_fn3;
        cp_jalr_fn3: coverpoint tx.cu_fn_3 {
            bins valid_jalr   = {3'b000};   // fn_3=0 only valid JALR
            bins invalid_jalr = {[3'b001:3'b111]};  // all others hit default
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR — instantiate all covergroups
    // ─────────────────────────────────────────────────────────
    function new(string name = "cu_coverage",
                 uvm_component parent = null);
        super.new(name, parent);
        cg_opcode      = new();
        cg_rtype_fn3_fn7 = new();
        cg_itype_fn3   = new();
        cg_load_width  = new();
        cg_store_width = new();
        cg_branch_cond = new();
        cg_mext_ops    = new();
        cg_ctrl_signals = new();
        cg_illegal_opc = new();
        cg_jalr_fn3    = new();
    endfunction

    // ─────────────────────────────────────────────────────────
    // SAMPLE_COVERAGE — called by base write() on every tx
    // Applies opcode guards so only relevant CGs are sampled
    // ─────────────────────────────────────────────────────────
    virtual function void sample_coverage();

        // CG-01 — always sample
        cg_opcode.sample();

        // CG-02 — R-TYPE only
        if (tx.cu_op_code == `OPCODE_RTYPE)
            cg_rtype_fn3_fn7.sample();

        // CG-03 — I-TYPE only
        if (tx.cu_op_code == `OPCODE_ITYPE)
            cg_itype_fn3.sample();

        // CG-04 — LOAD only
        if (tx.cu_op_code == `OPCODE_LTYPE)
            cg_load_width.sample();

        // CG-05 — STORE only
        if (tx.cu_op_code == `OPCODE_STYPE)
            cg_store_width.sample();

        // CG-06 — BRANCH only
        if (tx.cu_op_code == `OPCODE_BTYPE)
            cg_branch_cond.sample();

        // CG-07 — M-extension only (RTYPE + FUNCT7_MEXT)
        if (tx.cu_op_code == `OPCODE_RTYPE &&
            tx.cu_fn_7    == `FUNCT7_MEXT)
            cg_mext_ops.sample();

        // CG-08 — always sample (all control signals)
        cg_ctrl_signals.sample();

        // CG-09 — illegal opcodes only
        if (!(tx.cu_op_code inside {
                `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
                `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JAL,
                `OPCODE_JALR,  `OPCODE_LUI,   `OPCODE_AUIPC}))
            cg_illegal_opc.sample();

        // CG-10 — JALR only
        if (tx.cu_op_code == `OPCODE_JALR)
            cg_jalr_fn3.sample();

    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE — per-CG coverage breakdown
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("COV_REPORT", $sformatf(
            "\n╔══════════════════════════════════════════════╗\
             \n║  CONTROL UNIT COVERAGE REPORT                ║\
             \n╠══════════════════════════════════════════════╣\
             \n║  Samples taken   : %-6d                     ║\
             \n║  Overall Cov     : %0.2f%%                    ║\
             \n╠══════════════════════════════════════════════╣\
             \n║  CG-01 op_code       : %0.2f%%                ║\
             \n║  CG-02 R-fn3×fn7     : %0.2f%%                ║\
             \n║  CG-03 I-fn3         : %0.2f%%                ║\
             \n║  CG-04 Load width    : %0.2f%%                ║\
             \n║  CG-05 Store width   : %0.2f%%                ║\
             \n║  CG-06 Branch cond   : %0.2f%%                ║\
             \n║  CG-07 M-ext ops     : %0.2f%%                ║\
             \n║  CG-08 Ctrl signals  : %0.2f%%                ║\
             \n║  CG-09 Illegal opc   : %0.2f%%                ║\
             \n║  CG-10 JALR fn_3     : %0.2f%%                ║\
             \n╚══════════════════════════════════════════════╝",
            sample_count,
            $get_coverage(),
            cg_opcode.get_coverage(),
            cg_rtype_fn3_fn7.get_coverage(),
            cg_itype_fn3.get_coverage(),
            cg_load_width.get_coverage(),
            cg_store_width.get_coverage(),
            cg_branch_cond.get_coverage(),
            cg_mext_ops.get_coverage(),
            cg_ctrl_signals.get_coverage(),
            cg_illegal_opc.get_coverage(),
            cg_jalr_fn3.get_coverage()
        ), UVM_LOW)
    endfunction

endclass : cu_coverage

`endif // CU_COVERAGE_SV
