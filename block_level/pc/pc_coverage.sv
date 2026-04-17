`ifndef PC_COVERAGE_SV
`define PC_COVERAGE_SV

// ============================================================
// FILE    : pc_coverage.sv
// PURPOSE : PC functional coverage — extends riscv_base_coverage
//           Implements CG01-CG04 as per test plan
//           FIX: Added 'wildcard' keyword to no_rst bin in
//                cg03_rst to prevent CPBRM/PSBU warnings and
//                bin exclusion.
// ============================================================

class pc_coverage extends riscv_base_coverage #(pc_seq_item);

    // Current transaction handle (set before sampling)
    pc_seq_item pc_tx;

    // ── CG01: PC_SRC bins + cross with freeze ────────────────
    covergroup cg01_pc_src;
        // All 5 legal PC_SRC values + undefined catch-all
        cp_pc_src: coverpoint pc_tx.pc_src_in {
            bins seq_fetch  = {3'b000};            // PC+4
            bins branch     = {3'b001};            // PC_TARGET
            bins jalr       = {3'b010};            // JALR_PC
            bins mret       = {3'b011};            // MRET_PC
            bins trap       = {3'b100};            // TRAP_PC
            bins undef      = {[3'b101:3'b111]};   // undefined
        }
        // Freeze state
        cp_freeze: coverpoint pc_tx.newpc_freeze_out {
            bins active = {1'b0};   // not frozen
            bins frozen = {1'b1};   // frozen
        }
        // Cross: every PC_SRC value x both freeze states
        cx_src_freeze: cross cp_pc_src, cp_freeze;
    endgroup

    // ── CG02: Freeze Source Breakdown ────────────────────────
    covergroup cg02_freeze;
        // Overall freeze state
        cp_freeze: coverpoint pc_tx.newpc_freeze_out {
            bins active = {1'b0};
            bins frozen = {1'b1};
        }
        // Freeze caused by which source
        cp_freeze_src: coverpoint {pc_tx.pc_freeze_in, pc_tx.buf_full_in} {
            bins no_freeze      = {2'b00};  // neither
            bins pc_freeze_only = {2'b10};  // only PC_FREEZE
            bins buf_full_only  = {2'b01};  // only Buffer_full
            bins both_freeze    = {2'b11};  // both asserted
        }
        // Reset state
        cp_rst: coverpoint pc_tx.rst_in {
            bins asserted   = {1'b1};
            bins deasserted = {1'b0};
        }
        // Cross: freeze source x reset
        cx_freeze_rst: cross cp_freeze, cp_rst;
    endgroup

    // ── CG03: Reset Coverage ─────────────────────────────────
    covergroup cg03_rst;
        cp_rst: coverpoint pc_tx.rst_in {
            bins asserted   = {1'b1};
            bins deasserted = {1'b0};
        }
        // Reset during different PC_SRC scenarios
        cp_rst_with_src: coverpoint {pc_tx.rst_in, pc_tx.pc_src_in[2:0]} {
            bins rst_with_seq    = {4'b1_000};  // RST during sequential
            bins rst_with_branch = {4'b1_001};  // RST during branch
            bins rst_with_jalr   = {4'b1_010};  // RST during JALR
            bins rst_with_mret   = {4'b1_011};  // RST during MRET
            bins rst_with_trap   = {4'b1_100};  // RST during trap
            // FIX: Added 'wildcard' keyword so ? bits are treated
            // as don't-cares. Without it VCS drops the bin entirely
            // (CPBRM + PSBU warnings) and this coverage point is lost.
            wildcard bins no_rst = {4'b0_???};  // no reset (any pc_src)
        }
        // RST + FREEZE combination
        cp_rst_freeze: coverpoint {pc_tx.rst_in, pc_tx.newpc_freeze_out} {
            bins normal         = {2'b00};  // no rst, no freeze
            bins freeze_only    = {2'b01};  // freeze, no rst
            bins rst_only       = {2'b10};  // rst, no freeze
            bins rst_and_freeze = {2'b11};  // both — rst wins
        }
    endgroup

    // ── CG04: PC_Current Boundary Values ─────────────────────
    covergroup cg04_pc_values;
        cp_pc_current: coverpoint pc_tx.pc_current_out {
            bins zero        = {32'h00000000};
            bins max_aligned = {32'hFFFFFFFC};
            bins mid_range   = {[32'h00001000:32'h0FFFEFFF]};
            bins wrap        = {32'h00000000};
        }
        // PC_NEXT boundary — must always be PC+4
        cp_pc_next: coverpoint pc_tx.pc_next_out {
            bins zero_next = {32'h00000004};
            bins max_next  = {32'h00000000};
            bins mid_next  = {[32'h00001004:32'h0FFFF003]};
        }
        // Wrap detection: PC_NEXT < PC_CURRENT (overflow)
        cp_wrap: coverpoint (pc_tx.pc_next_out < pc_tx.pc_current_out) {
            bins wrap_occurred = {1'b1};
            bins no_wrap       = {1'b0};
        }
    endgroup

    `uvm_component_utils(pc_coverage)

    // ── CONSTRUCTOR — instantiate all covergroups ─────────────
    function new(string name="pc_coverage", uvm_component parent=null);
        super.new(name, parent);
        cg01_pc_src    = new();
        cg02_freeze    = new();
        cg03_rst       = new();
        cg04_pc_values = new();
    endfunction

    // ── SAMPLE_COVERAGE — called by base write() ──────────────
    virtual function void sample_coverage();
        if (!$cast(pc_tx, tx))
            `uvm_fatal("PC_COV","Cast to pc_seq_item failed")

        cg01_pc_src.sample();
        cg02_freeze.sample();
        cg03_rst.sample();
        cg04_pc_values.sample();
    endfunction

    // ── REPORT PHASE — per-covergroup summary ─────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("PC_COV_REPORT", $sformatf(
            "\n========================================\
             \n  FUNCTIONAL COVERAGE REPORT\
             \n  CG01 PC_SRC+Freeze  : %0.2f%%\
             \n  CG02 Freeze Sources : %0.2f%%\
             \n  CG03 Reset Coverage : %0.2f%%\
             \n  CG04 PC Boundaries  : %0.2f%%\
             \n  TOTAL Coverage      : %0.2f%%\
             \n========================================",
            cg01_pc_src.get_coverage(),
            cg02_freeze.get_coverage(),
            cg03_rst.get_coverage(),
            cg04_pc_values.get_coverage(),
            $get_coverage()
        ), UVM_LOW)
    endfunction

endclass

`endif
