`ifndef EXTEND_UNIT_COVERAGE_SV
`define EXTEND_UNIT_COVERAGE_SV

// ============================================================
// FILE    : extend_unit_coverage.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Functional coverage for the extend_unit block
//           Extends riscv_base_coverage — inherits write(),
//           the sample_count tracker, and report_phase.
//
//   Overrides:
//     sample_coverage() — calls cg_extend.sample()
//
//   Coverpoints:
//     cp_imm_src     — CG1: all 7 valid immediate types + undef
//     cp_sign_bit    — CG2: positive / negative sign extension
//     cx_type_sign   — CG3: cross: each type x sign polarity (14 bins)
//     cp_imm_extremes— CG4: all-zeros, all-ones, max+, max-, other
//     cp_imm_ex_out  — CG5: imm_ex=0x0, imm_ex=0xFFFFFFFF, LSB=0, other
//     cp_result_msbs — upper 12 bits: 0x000 / 0xFFF / mixed
//     cp_result_lsb  — LSB of output: 0 or 1
//     cx_type_extreme— cross: each type x extreme immediate
// ============================================================

`include "riscv_pkg.sv"
import riscv_pkg::*;

class extend_unit_coverage extends riscv_base_coverage #(extend_unit_seq_item);

    `uvm_component_utils(extend_unit_coverage)

    // ── Covergroup ────────────────────────────────────────────
    covergroup cg_extend;

        // ── CG1: All 7 valid imm_src encodings ───────────────
        // Goal: all 8 bins hit (7 valid + 1 undefined)
        cp_imm_src: coverpoint tx.imm_src {
            bins i_type    = {`I_TYPE};
            bins s_type    = {`S_TYPE};
            bins b_type    = {`B_TYPE};
            bins u_lui     = {`U_LUI};
            bins u_auipc   = {`U_AUIPC};
            bins j_type    = {`J_TYPE};
            bins i_jalr    = {`I_JALR};
            bins undef = {`IMM_UNDEF};
        }

        // ── CG2: Sign bit of incoming immediate ───────────────
        // Goal: both bins hit 200+ times
        cp_sign_bit: coverpoint tx.imm[31] {
            bins positive = {1'b0};   // imm[31]=0 — zero/positive extension
            bins negative = {1'b1};   // imm[31]=1 — negative sign extension
        }

        // ── CG4: Immediate boundary values ───────────────────
        // Goal: all 5 bins hit
        // Max positive I-type: imm[31:20]=12'h7FF (imm[31]=0, [30:20]=all 1s)
        // Max negative I-type: imm[31:20]=12'h800 (imm[31]=1, [30:20]=all 0s)
        cp_imm_extremes: coverpoint tx.imm {
            bins all_zero    = {25'h0000000};          // imm = all zeros
            bins all_ones    = {25'h1FFFFFF};           // imm = all ones
            bins max_pos_i   = {25'h0FFE00};            // imm[31]=0, [30:20]=7FF -> +2047
            bins max_neg_i   = {25'h1800000};           // imm[31]=1, [30:20]=000 -> -2048
            bins other       = default;
        }

        // ── CG5: imm_ex output boundary values ───────────────
        // Goal: all 4 bins hit
        cp_imm_ex_out: coverpoint tx.imm_ex {
            bins all_zero    = {32'h00000000};          // zero result
            bins all_ones    = {32'hFFFFFFFF};          // all ones result
            bins lsb_zero    = {[32'h00000000:32'hFFFFFFFE]} with (item[0] == 0); // B/J type LSB=0
            bins other       = default;
        }

        // ── Output MSBs: 0x000=positive, 0xFFF=negative ──────
        cp_result_msbs: coverpoint tx.imm_ex[31:20] {
            bins zero_msbs = {12'h000};   // positive sign extension
            bins ones_msbs = {12'hFFF};   // negative sign extension
            bins mixed     = default;     // U-type / partial
        }

        // ── Output LSB: B/J types must always produce 0 ──────
        cp_result_lsb: coverpoint tx.imm_ex[0] {
            bins lsb_zero = {1'b0};   // B-type and J-type always here
            bins lsb_one  = {1'b1};   // I/S/U types can be here
        }

        // ── CG3: Cross — every type x both sign polarities ───
        // Goal: all 14 bins hit (7 types x 2 sign values)
        cx_type_sign: cross cp_imm_src, cp_sign_bit {
            ignore_bins ig_undef = binsof(cp_imm_src.undef);
        }

        // ── Cross — every type x extreme immediate values ─────
        cx_type_extreme: cross cp_imm_src, cp_imm_extremes {
            ignore_bins ig_undef = binsof(cp_imm_src.undef);
        }

        // ── Cross — every type x output MSBs ─────────────────
        cx_type_msbs: cross cp_imm_src, cp_result_msbs {
            ignore_bins ig_undef = binsof(cp_imm_src.undef);
        }

    endgroup : cg_extend

    // ── Constructor ───────────────────────────────────────────
    function new(string name = "extend_unit_coverage",
                 uvm_component parent = null);
        super.new(name, parent);
        cg_extend = new();
    endfunction

    // ── sample_coverage — called by base write() ──────────────
    virtual function void sample_coverage();
        cg_extend.sample();
    endfunction

    // ── Report phase: detailed coverage summary ───────────────
    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("EXT_COV",
            $sformatf(
                "\n  ======= EXTEND UNIT COVERAGE REPORT =======\
                 \n  cg_extend overall     : %0.2f%%\
                 \n  CG1 cp_imm_src        : %0.2f%%\
                 \n  CG2 cp_sign_bit       : %0.2f%%\
                 \n  CG3 cx_type_sign      : %0.2f%%\
                 \n  CG4 cp_imm_extremes   : %0.2f%%\
                 \n  CG5 cp_imm_ex_out     : %0.2f%%\
                 \n  cp_result_msbs        : %0.2f%%\
                 \n  cp_result_lsb         : %0.2f%%\
                 \n  cx_type_extreme       : %0.2f%%\
                 \n  cx_type_msbs          : %0.2f%%\
                 \n  ============================================",
                cg_extend.get_coverage(),
                cg_extend.cp_imm_src.get_coverage(),
                cg_extend.cp_sign_bit.get_coverage(),
                cg_extend.cx_type_sign.get_coverage(),
                cg_extend.cp_imm_extremes.get_coverage(),
                cg_extend.cp_imm_ex_out.get_coverage(),
                cg_extend.cp_result_msbs.get_coverage(),
                cg_extend.cp_result_lsb.get_coverage(),
                cg_extend.cx_type_extreme.get_coverage(),
                cg_extend.cx_type_msbs.get_coverage()
            ), UVM_LOW)
    endfunction

endclass : extend_unit_coverage

`endif // EXTEND_UNIT_COVERAGE_SV
