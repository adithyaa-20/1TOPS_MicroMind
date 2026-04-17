`ifndef INST_DECODER_COVERAGE_SV
`define INST_DECODER_COVERAGE_SV
 
// ============================================================
// FILE    : inst_decoder_coverage.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Functional coverage for inst_decoder
//           Implements CG01–CG07 from verification plan.
//           Extends riscv_base_coverage — inherits write(),
//           sample_count, and report_phase.
//
//   CG01: cg_opcode    — all valid opcodes + illegal bin
//   CG02: cg_stall     — stall_active / stall_inactive
//   CG03: cg_funct3    — bins 0–7
//   CG04: cg_funct7    — normal(0x00) / alt(0x20)
//   CG05: cg_regs      — rd/rs1/rs2: 0, 1-30, 31
//   CG06: cg_sys_flags — ecall/ebreak/mret/csr_enable/none
//   CG07: cg_imm_range — zero/small(1-127)/large(128-4095)
//
//   Crosses: cg_opcode × cg_stall
//            cg_funct3 × cg_opcode
// ============================================================
 
class inst_decoder_coverage extends riscv_base_coverage #(inst_decoder_seq_item);
 
    `uvm_component_utils(inst_decoder_coverage)
 
    // ── CG01: Opcode coverage ─────────────────────────────────
    covergroup cg_opcode;
        cp_op: coverpoint tx.dec_op_code {
            bins r_type   = {`OPC_R_TYPE};
            bins i_arith  = {`OPC_I_ARITH};
            bins i_load   = {`OPC_LOAD};
            bins s_type   = {`OPC_STORE};
            bins b_type   = {`OPC_BRANCH};
            bins u_lui    = {`OPC_LUI};
            bins j_jal    = {`OPC_JAL};
            bins system   = {`OPC_SYSTEM};
            bins illegal  = default;
        }
    endgroup
 
    // ── CG02: Stall coverage ──────────────────────────────────
    covergroup cg_stall;
        cp_stall: coverpoint tx.stall_id {
            bins stall_active   = {1'b1};
            bins stall_inactive = {1'b0};
        }
    endgroup
 
    // ── CG03: funct3 coverage ─────────────────────────────────
    covergroup cg_funct3;
        cp_fn3: coverpoint tx.dec_fn_3 {
            bins fn3_0 = {3'h0};
            bins fn3_1 = {3'h1};
            bins fn3_2 = {3'h2};
            bins fn3_3 = {3'h3};
            bins fn3_4 = {3'h4};
            bins fn3_5 = {3'h5};
            bins fn3_6 = {3'h6};
            bins fn3_7 = {3'h7};
        }
    endgroup
 
    // ── CG04: funct7 coverage ─────────────────────────────────
    covergroup cg_funct7;
        cp_fn7: coverpoint tx.dec_fn_7 {
            bins normal = {7'h00};   // ADD, SRL, SLT etc
            bins alt    = {7'h20};   // SUB, SRA
            bins other  = default;
        }
    endgroup
 
    // ── CG05: Register address coverage ──────────────────────
    covergroup cg_regs;
        cp_rd: coverpoint tx.dec_rd {
            bins x0    = {5'b00000};
            bins mid   = {[5'b00001:5'b11110]};
            bins x31   = {5'b11111};
        }
        cp_rs1: coverpoint tx.dec_rs_1 {
            bins x0    = {5'b00000};
            bins mid   = {[5'b00001:5'b11110]};
            bins x31   = {5'b11111};
        }
        cp_rs2: coverpoint tx.dec_rs_2 {
            bins x0    = {5'b00000};
            bins mid   = {[5'b00001:5'b11110]};
            bins x31   = {5'b11111};
        }
    endgroup
 
    // ── CG06: SYSTEM flag coverage ────────────────────────────
    covergroup cg_sys_flags;
        cp_flags: coverpoint {tx.dec_ecall, tx.dec_ebreak,
                              tx.dec_mret,  tx.dec_csr_enable} {
            bins ecall_set     = {4'b1000};
            bins ebreak_set    = {4'b0100};
            bins mret_set      = {4'b0010};
            bins csr_set       = {4'b0001};
            bins none_set      = {4'b0000};
            illegal_bins multi = default;   // A03: one-hot enforced
        }
    endgroup
 
    // ── CG07: Immediate range coverage ───────────────────────
    covergroup cg_imm_range;
        cp_imm: coverpoint tx.dec_imm {
            bins zero         = {32'h0};
            bins small_val        = {[32'h1    : 32'h7F]};
            bins large_val        = {[32'h80   : 32'hFFF]};
            bins upper_bits   = {[32'h1000 : 32'hFFFFF000]};
            bins other        = default;
        }
    endgroup
 
    // ── Cross: opcode × stall ─────────────────────────────────
    covergroup cg_opcode_stall_cross;
        cp_op2: coverpoint tx.dec_op_code {
            bins r_type  = {`OPC_R_TYPE};
            bins i_arith = {`OPC_I_ARITH};
            bins i_load  = {`OPC_LOAD};
            bins s_type  = {`OPC_STORE};
            bins b_type  = {`OPC_BRANCH};
            bins u_lui   = {`OPC_LUI};
            bins j_jal   = {`OPC_JAL};
            bins system  = {`OPC_SYSTEM};
            bins illegal = default;
        }
        cp_stall2: coverpoint tx.stall_id {
            bins active   = {1'b1};
            bins inactive = {1'b0};
        }
        cx_op_stall: cross cp_op2, cp_stall2;
    endgroup
 
    // ── Cross: funct3 × opcode ────────────────────────────────
    covergroup cg_funct3_opcode_cross;
        cp_fn3x: coverpoint tx.dec_fn_3;
        cp_opx:  coverpoint tx.dec_op_code {
            bins r_type  = {`OPC_R_TYPE};
            bins i_arith = {`OPC_I_ARITH};
            bins s_type  = {`OPC_STORE};
            bins b_type  = {`OPC_BRANCH};
        }
        cx_fn3_op: cross cp_fn3x, cp_opx;
    endgroup
 
    // ── Constructor ───────────────────────────────────────────
    function new(string name = "inst_decoder_coverage",
                 uvm_component parent = null);
        super.new(name, parent);
        cg_opcode              = new();
        cg_stall               = new();
        cg_funct3              = new();
        cg_funct7              = new();
        cg_regs                = new();
        cg_sys_flags           = new();
        cg_imm_range           = new();
        cg_opcode_stall_cross  = new();
        cg_funct3_opcode_cross = new();
    endfunction
 
    // ── sample_coverage — called by base write() ───────────────
    virtual function void sample_coverage();
        cg_opcode.sample();
        cg_stall.sample();
        cg_funct3.sample();
        cg_funct7.sample();
        cg_regs.sample();
        cg_sys_flags.sample();
        cg_imm_range.sample();
        cg_opcode_stall_cross.sample();
        cg_funct3_opcode_cross.sample();
    endfunction
 
    // ── Report ────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("DEC_COV", $sformatf(
            "\n  CG01 cg_opcode            : %0.2f%%\
             \n  CG02 cg_stall             : %0.2f%%\
             \n  CG03 cg_funct3            : %0.2f%%\
             \n  CG04 cg_funct7            : %0.2f%%\
             \n  CG05 cg_regs              : %0.2f%%\
             \n  CG06 cg_sys_flags         : %0.2f%%\
             \n  CG07 cg_imm_range         : %0.2f%%\
             \n  cx   opcode×stall         : %0.2f%%\
             \n  cx   funct3×opcode        : %0.2f%%",
            cg_opcode.get_coverage(),
            cg_stall.get_coverage(),
            cg_funct3.get_coverage(),
            cg_funct7.get_coverage(),
            cg_regs.get_coverage(),
            cg_sys_flags.get_coverage(),
            cg_imm_range.get_coverage(),
            cg_opcode_stall_cross.get_coverage(),
            cg_funct3_opcode_cross.get_coverage()
        ), UVM_LOW)
    endfunction
 
endclass : inst_decoder_coverage
 
`endif // INST_DECODER_COVERAGE_SV
