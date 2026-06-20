// ============================================================
// muldiv_coverage.sv — Functional Coverage for MulDivUnit
// ============================================================
`ifndef MULDIV_COVERAGE_SV
`define MULDIV_COVERAGE_SV

class muldiv_coverage extends uvm_subscriber #(muldiv_seq_item);

    `uvm_component_utils(muldiv_coverage)

    // Current transaction under coverage sampling
    muldiv_seq_item tx;

    // --------------------------------------------------------
    // CG01 + CG02 + CG03 — Operation, Sign, Special Cases
    // --------------------------------------------------------
    covergroup cg_muldiv;

        // CG01: All 8 valid operation encodings
        cp_op: coverpoint tx.alu_ctrl {
            bins mul    = {`ALU_MUL};
            bins mulh   = {`ALU_MULH};
            bins mulsu  = {`ALU_MULSU};
            bins mulu   = {`ALU_MULU};
            bins div    = {`ALU_DIV};
            bins divu   = {`ALU_DIVU};
            bins rem    = {`ALU_REM};
            bins remu   = {`ALU_REMU};
            illegal_bins invalid = default;
        }

        // CG02: Sign combination of rd_1 and rd_2
        cp_sign: coverpoint {tx.rd_1[31], tx.rd_2[31]} {
            bins pp = {2'b00};   // positive x positive
            bins pn = {2'b01};   // positive x negative
            bins np = {2'b10};   // negative x positive
            bins nn = {2'b11};   // negative x negative
        }

        // CG03: Special cases
        cp_special: coverpoint ({(tx.rd_2 == 32'd0 &&
                                   tx.alu_ctrl inside {`ALU_DIV,`ALU_DIVU,`ALU_REM,`ALU_REMU}),
                                  (tx.alu_ctrl inside {`ALU_DIV,`ALU_REM} &&
                                   tx.rd_1 == 32'h80000000 &&
                                   tx.rd_2 == 32'hFFFFFFFF)}) {
            bins div_by_zero    = {2'b10};
            bins ovf            = {2'b01};
            bins normal         = {2'b00};
        }

        // CG04: Busy duration bucket
        cp_busy_duration: coverpoint tx.busy_cycle_count {
            bins zero_cycle = {0};
            bins full_32    = {32};
            illegal_bins other = default;
        }

        // CG05: rd_1 extreme values
        cp_rd1_extreme: coverpoint tx.rd_1 {
            bins zero        = {32'h00000000};
            bins max_pos     = {32'h7FFFFFFF};
            bins min_neg     = {32'h80000000};
            bins all_ones    = {32'hFFFFFFFF};
            bins other       = default;
        }

        // CG06: rd_2 extreme values
        cp_rd2_extreme: coverpoint tx.rd_2 {
            bins zero        = {32'h00000000};
            bins max_pos     = {32'h7FFFFFFF};
            bins min_neg     = {32'h80000000};
            bins all_ones    = {32'hFFFFFFFF};
            bins other       = default;
        }

        // CG07: Reset-during-operation (set by sequences/driver)
        cp_reset_mid_op: coverpoint tx.do_reset {
            bins reset_inject = {1'b1};
            bins no_reset     = {1'b0};
        }

        // Cross: Operation x Sign combination (cx_op_sign)
        cx_op_sign: cross cp_op, cp_sign;

        // Cross: Operation x Special case (cx_op_special)
        cx_op_special: cross cp_op, cp_special {
            // Ignore undefined combinations (mul ops can't have div-by-zero)
            ignore_bins mul_dbz = binsof(cp_op.mul)   && binsof(cp_special.div_by_zero);
            ignore_bins mulh_dbz= binsof(cp_op.mulh)  && binsof(cp_special.div_by_zero);
            ignore_bins mulsu_dbz=binsof(cp_op.mulsu) && binsof(cp_special.div_by_zero);
            ignore_bins mulu_dbz= binsof(cp_op.mulu)  && binsof(cp_special.div_by_zero);
            ignore_bins mul_ovf = binsof(cp_op.mul)   && binsof(cp_special.ovf);
            ignore_bins mulh_ovf= binsof(cp_op.mulh)  && binsof(cp_special.ovf);
            ignore_bins mulsu_ovf=binsof(cp_op.mulsu) && binsof(cp_special.ovf);
            ignore_bins mulu_ovf= binsof(cp_op.mulu)  && binsof(cp_special.ovf);
            ignore_bins divu_ovf= binsof(cp_op.divu)  && binsof(cp_special.ovf);
            ignore_bins remu_ovf= binsof(cp_op.remu)  && binsof(cp_special.ovf);
        }

    endgroup : cg_muldiv

    function new(string name = "muldiv_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_muldiv = new();
    endfunction

    // Called by uvm_subscriber infrastructure from ap_imp
    function void write(muldiv_seq_item t);
        tx = t;
        cg_muldiv.sample();
        `uvm_info("COV", $sformatf("Coverage sampled: alu_ctrl=%0d cg_cov=%.1f%%",
            tx.alu_ctrl, cg_muldiv.get_inst_coverage()), UVM_HIGH)
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV_REPORT",
            $sformatf("===== Functional Coverage: %.2f%% =====",
                cg_muldiv.get_inst_coverage()), UVM_NONE)
    endfunction

endclass : muldiv_coverage

`endif // MULDIV_COVERAGE_SV
