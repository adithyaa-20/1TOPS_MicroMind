`ifndef CU_COVERAGE_SV
`define CU_COVERAGE_SV

// ============================================================
// FILE    : cu_coverage.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : Functional coverage for the Control Unit.
//           Implements covergroups CG-01 through CG-16 as
//           defined in the verification plan Section 7/8.
//
//  CG-01  op_code distribution         — all 10 valid opcodes
//  CG-02  R-type fn_3 × fn_7 cross     — every opcode/fn_3/fn_7 combo
//  CG-03  I-type fn_3 distribution     — all 8 funct3 values
//  CG-04  Load width coverage          — LB LH LW LBU LHU
//  CG-05  Store width coverage         — SB SH SW
//  CG-06  Branch condition coverage    — all 6 branch types
//  CG-07  M-extension fn_3 coverage    — all 8 M-ext ops
//  CG-08  Control signal combinations  — key signal combinations
//  CG-09  Illegal opcode coverage      — at least some illegal values
//  CG-10  JALR fn_3 coverage           — fn_3=0 (valid) and fn_3!=0
//  CG-11  SYSTEM fn_3 coverage         — priv / CSR register / CSR imm
//  CG-12  opcode × fn_3 cross          — plan TC-701/702/706
//  CG-13  {R,I,SYSTEM} × fn_3 × fn_7   — plan TC-703/706
//  CG-14  all 128 opcodes / 128 fn_7   — plan TC-701/703
//  CG-15  output-value patterns        — plan TC-707
//  CG-16  ISA class × fn_3             — BASE / M-EXT / CSR / illegal
//                                        (proves max-volume ISA pass)
// ============================================================

class cu_coverage extends riscv_base_coverage #(cu_seq_item);

    `uvm_component_utils(cu_coverage)

    // ISA class of the sampled transaction (set in sample_coverage):
    //   0 = BASE (RV32I decoded opcodes, incl. R-type non-MEXT, FENCE)
    //   1 = M-EXT (R-type with fn_7 == MEXT)
    //   2 = CSR/SYSTEM
    //   3 = illegal (undecoded opcode)
    bit [1:0] isa_cls;

    // ─────────────────────────────────────────────────────────
    // CG-01 — Opcode distribution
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
            bins fence  = {`OPCODE_FENCE};
            bins system = {`OPCODE_SYSTEM};
            bins illegal = default;
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-02 — R-type fn_3 × fn_7 cross coverage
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
    // ─────────────────────────────────────────────────────────
    covergroup cg_ctrl_signals;
        cp_mem_wr: coverpoint tx.dut_mem_wr {
            bins asserted   = {1'b1};
            bins deasserted = {1'b0};
        }
        cp_mem_r: coverpoint tx.dut_mem_r {
            bins asserted   = {1'b1};
            bins deasserted = {1'b0};
        }
        cp_reg_wr: coverpoint tx.dut_reg_wr {
            bins asserted   = {1'b1};
            bins deasserted = {1'b0};
        }
        cp_alu_src: coverpoint tx.dut_alu_src {
            bins reg_src = {1'b0};
            bins imm_src = {1'b1};
        }
        cp_result_src: coverpoint tx.dut_result_src {
            bins alu       = {`RESULT_ALU};
            bins mem       = {`RESULT_MEM};
            bins next_addr = {`RESULT_NEXT_ADDR};
            bins target    = {`RESULT_TARGET};
            bins imm_ex    = {`RESULT_IMM_EX};
            bins md        = {`RESULT_MD};
            bins csr       = {`RESULT_CSR};
        }
        cx_mem_mutex: cross cp_mem_wr, cp_mem_r {
            illegal_bins both_high = binsof(cp_mem_wr.asserted) &&
                                     binsof(cp_mem_r.asserted);
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-09 — Illegal opcode coverage
    // ─────────────────────────────────────────────────────────
    covergroup cg_illegal_opc;
        cp_ill: coverpoint tx.cu_op_code {
            bins illegal_range = default;
            bins ill_01 = {7'h01};
            bins ill_08 = {7'h08};
            bins ill_10 = {7'h10};
            bins ill_7e = {7'h7E};
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-10 — JALR fn_3 coverage
    // ─────────────────────────────────────────────────────────
    covergroup cg_jalr_fn3;
        cp_jalr_fn3: coverpoint tx.cu_fn_3 {
            bins valid_jalr   = {3'b000};   // fn_3=0 only valid JALR
            bins invalid_jalr = {[3'b001:3'b111]};  // all others hit default
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-11 — SYSTEM fn_3 coverage
    // ─────────────────────────────────────────────────────────
    covergroup cg_system_fn3;
        cp_sys_fn3: coverpoint tx.cu_fn_3 {
            bins priv   = {3'b000};   // ecall/ebreak/mret
            bins csrrw  = {3'b001};
            bins csrrs  = {3'b010};
            bins csrrc  = {3'b011};
            bins rsvd   = {3'b100};
            bins csrrwi = {3'b101};
            bins csrrsi = {3'b110};
            bins csrrci = {3'b111};
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-12 — opcode × fn_3 cross (all 11 decoded opcodes + illegal)
    // ─────────────────────────────────────────────────────────
    covergroup cg_p_opc_x_fn3;
        cp_opc: coverpoint tx.cu_op_code {
            bins rtype  = {`OPCODE_RTYPE};  bins itype = {`OPCODE_ITYPE};
            bins ltype  = {`OPCODE_LTYPE};  bins stype = {`OPCODE_STYPE};
            bins btype  = {`OPCODE_BTYPE};  bins jal   = {`OPCODE_JAL};
            bins jalr   = {`OPCODE_JALR};   bins lui   = {`OPCODE_LUI};
            bins auipc  = {`OPCODE_AUIPC};  bins fence = {`OPCODE_FENCE};
            bins system = {`OPCODE_SYSTEM};
            bins illegal = {[0:127]} with (!(item inside {
                `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE, `OPCODE_STYPE,
                `OPCODE_BTYPE, `OPCODE_JAL, `OPCODE_JALR, `OPCODE_LUI,
                `OPCODE_AUIPC, `OPCODE_FENCE, `OPCODE_SYSTEM}));
        }
        cp_fn3: coverpoint tx.cu_fn_3 { bins f3[] = {[0:7]}; }
        cx_opc_fn3: cross cp_opc, cp_fn3;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-13 — {R, I, SYSTEM} × fn_3 × fn_7 class
    // ─────────────────────────────────────────────────────────
    covergroup cg_p_opc_f3_f7;
        cp_opc: coverpoint tx.cu_op_code {
            bins rtype = {`OPCODE_RTYPE}; bins itype = {`OPCODE_ITYPE};
            bins system = {`OPCODE_SYSTEM};
        }
        cp_fn3: coverpoint tx.cu_fn_3 { bins f3[] = {[0:7]}; }
        cp_fn7: coverpoint tx.cu_fn_7 {
            bins normal = {`FUNCT7_NORMAL}; bins alt = {`FUNCT7_ALT};
            bins mext   = {`FUNCT7_MEXT};
            bins other  = {[0:127]} with (!(item inside
                          {`FUNCT7_NORMAL, `FUNCT7_ALT, `FUNCT7_MEXT}));
        }
        cx_opc_f3_f7: cross cp_opc, cp_fn3, cp_fn7;
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-14 — all 128 opcodes / all 128 fn_7 values
    // ─────────────────────────────────────────────────────────
    covergroup cg_p_full_range;
        cp_op128: coverpoint tx.cu_op_code { bins op[] = {[0:127]}; }
        cp_f7128: coverpoint tx.cu_fn_7    { bins f7[] = {[0:127]}; }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-15 — output-value patterns
    // ─────────────────────────────────────────────────────────
    covergroup cg_p_outputs;
        cp_ctrl: coverpoint {tx.dut_mem_wr, tx.dut_mem_r, tx.dut_reg_wr,
                             tx.dut_alu_src, tx.dut_use_rs1, tx.dut_use_rs2} {
            bins idle    = {6'b000000};   // illegal/FENCE/priv/bad JALR
            bins wb_only = {6'b001000};   // LUI/AUIPC/JAL/CSR-imm
            bins csr_rs1 = {6'b001010};   // CSRRW/S/C
            bins rtype   = {6'b001011};
            bins imm_alu = {6'b001110};   // I-type / JALR
            bins load    = {6'b011110};
            bins store   = {6'b100111};
            bins branch  = {6'b000011};
            illegal_bins any_other = default;
        }
        cp_alu: coverpoint tx.dut_alu_ctrl {
            bins dflt = {`ALU_DEFAULT};
            bins add = {`ALU_ADD};   bins sub = {`ALU_SUB};   bins sll = {`ALU_SLL};
            bins slt = {`ALU_SLT};   bins sltu = {`ALU_SLTU}; bins xor_ = {`ALU_XOR};
            bins srl = {`ALU_SRL};   bins sra = {`ALU_SRA};   bins or_ = {`ALU_OR};
            bins and_ = {`ALU_AND};  bins mul = {`ALU_MUL};   bins mulh = {`ALU_MULH};
            bins mulsu = {`ALU_MULSU}; bins mulu = {`ALU_MULU}; bins div = {`ALU_DIV};
            bins divu = {`ALU_DIVU}; bins rem = {`ALU_REM};   bins remu = {`ALU_REMU};
            bins addi = {`ALU_ADDI}; bins slli = {`ALU_SLLI}; bins slti = {`ALU_SLTI};
            bins sltiu = {`ALU_SLTIU}; bins xori = {`ALU_XORI}; bins srli = {`ALU_SRLI};
            bins srai = {`ALU_SRAI}; bins ori = {`ALU_ORI};   bins andi = {`ALU_ANDI};
            bins lb = {`ALU_LB}; bins lh = {`ALU_LH}; bins lw = {`ALU_LW};
            bins lbu = {`ALU_LBU}; bins lhu = {`ALU_LHU};
            bins sb = {`ALU_SB}; bins sh = {`ALU_SH}; bins sw = {`ALU_SW};
            bins beq = {`ALU_BEQ}; bins bne = {`ALU_BNE}; bins blt = {`ALU_BLT};
            bins bge = {`ALU_BGE}; bins bltu = {`ALU_BLTU}; bins bgeu = {`ALU_BGEU};
            bins jalr = {`ALU_JALR};
        }
        cp_imm: coverpoint tx.dut_imm_src {
            bins itype = {`IMM_ITYPE}; bins stype = {`IMM_STYPE}; bins btype = {`IMM_BTYPE};
            bins lui = {`IMM_LUI}; bins auipc = {`IMM_AUIPC}; bins jal = {`IMM_JAL};
            bins jalr = {`IMM_JALR};
        }
    endgroup

    // ─────────────────────────────────────────────────────────
    // CG-16 — ISA class × fn_3
    // Proves every test ends with BASE, M-EXT and CSR traffic at
    // every fn_3 value (the ISA-MAX pass).
    // ─────────────────────────────────────────────────────────
    covergroup cg_isa_class;
        cp_cls: coverpoint isa_cls {
            bins base    = {2'd0};
            bins mext    = {2'd1};
            bins csr     = {2'd2};
            bins illegal = {2'd3};
        }
        cp_f3: coverpoint tx.cu_fn_3 { bins f3[] = {[0:7]}; }
        cx_cls_f3: cross cp_cls, cp_f3;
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
        cg_system_fn3  = new();
        cg_p_opc_x_fn3  = new();
        cg_p_opc_f3_f7  = new();
        cg_p_full_range = new();
        cg_p_outputs    = new();
        cg_isa_class    = new();
    endfunction

    // ─────────────────────────────────────────────────────────
    // SAMPLE_COVERAGE — called by base write() on every tx
    // ─────────────────────────────────────────────────────────
    virtual function void sample_coverage();

        // Classify transaction for CG-16
        if (tx.cu_op_code == `OPCODE_SYSTEM)
            isa_cls = 2'd2;
        else if (tx.cu_op_code == `OPCODE_RTYPE &&
                 tx.cu_fn_7    == `FUNCT7_MEXT)
            isa_cls = 2'd1;
        else if (tx.cu_op_code inside {
                    `OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE,
                    `OPCODE_STYPE, `OPCODE_BTYPE, `OPCODE_JAL,
                    `OPCODE_JALR,  `OPCODE_LUI,   `OPCODE_AUIPC,
                    `OPCODE_FENCE})
            isa_cls = 2'd0;
        else
            isa_cls = 2'd3;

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
                `OPCODE_JALR,  `OPCODE_LUI,   `OPCODE_AUIPC,
                `OPCODE_FENCE, `OPCODE_SYSTEM}))
            cg_illegal_opc.sample();

        // CG-10 — JALR only
        if (tx.cu_op_code == `OPCODE_JALR)
            cg_jalr_fn3.sample();

        // CG-11 — SYSTEM only
        if (tx.cu_op_code == `OPCODE_SYSTEM)
            cg_system_fn3.sample();

        // CG-12..CG-16 — plan coverage, always sample
        cg_p_opc_x_fn3.sample();
        cg_p_opc_f3_f7.sample();
        cg_p_full_range.sample();
        cg_p_outputs.sample();
        cg_isa_class.sample();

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
             \n║  CG-11 SYSTEM fn_3   : %0.2f%%                ║\
             \n║  CG-12 opc x fn_3    : %0.2f%%                ║\
             \n║  CG-13 R/I/SYS f3xf7 : %0.2f%%                ║\
             \n║  CG-14 full range    : %0.2f%%                ║\
             \n║  CG-15 output values : %0.2f%%                ║\
             \n║  CG-16 ISA class x f3: %0.2f%%                ║\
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
            cg_jalr_fn3.get_coverage(),
            cg_system_fn3.get_coverage(),
            cg_p_opc_x_fn3.get_coverage(),
            cg_p_opc_f3_f7.get_coverage(),
            cg_p_full_range.get_coverage(),
            cg_p_outputs.get_coverage(),
            cg_isa_class.get_coverage()
        ), UVM_LOW)
    endfunction

endclass : cu_coverage

`endif // CU_COVERAGE_SV
