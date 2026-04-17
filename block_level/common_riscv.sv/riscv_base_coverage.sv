`ifndef RISCV_BASE_COVERAGE_SV
`define RISCV_BASE_COVERAGE_SV

// ============================================================
// FILE    : riscv_base_coverage.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Base coverage collector — write() and report
//           shared by ALL 20 blocks
//           Each block ONLY overrides sample_coverage()
//           and defines its own covergroups
//
// NOTE    : Extends uvm_subscriber which gives a built-in
//           analysis_export automatically — no manual
//           port creation needed
// ============================================================

class riscv_base_coverage #(
    type REQ = riscv_base_seq_item
) extends uvm_subscriber #(REQ);

    // Current transaction handle — used by covergroups
    REQ tx;

    // Coverage statistics
    int unsigned sample_count;

    `uvm_component_param_utils(riscv_base_coverage #(REQ))

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "riscv_base_coverage",
                 uvm_component parent = null);
        super.new(name, parent);
        sample_count = 0;
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE
    // uvm_subscriber creates analysis_export automatically
    // Block coverage class creates its covergroups here
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("BASE_COV",
            $sformatf("Coverage %s ready", get_full_name()),
            UVM_HIGH)
    endfunction

    // ─────────────────────────────────────────────────────────
    // WRITE — called automatically when monitor broadcasts
    // Cast to correct type, then sample covergroups
    // Identical for ALL 20 coverage classes
    // ─────────────────────────────────────────────────────────
    function void write(REQ t);
        $cast(tx, t);

        // Skip undefined transactions
        if (tx.trans_type == "UNDEFINED") return;

        // Sample block-specific covergroups
        // This is the ONLY function that changes per block
        sample_coverage();

        sample_count++;

        `uvm_info("BASE_COV",
            $sformatf("Coverage sampled #%0d", sample_count),
            UVM_DEBUG)
    endfunction

    // ─────────────────────────────────────────────────────────
    // SAMPLE_COVERAGE — MUST be overridden by every block
    //
    // Example for ext_coverage:
    //   covergroup cg_imm_src;
    //       cp_src: coverpoint tx.imm_src {
    //           bins i_type   = {`I_TYPE};
    //           bins s_type   = {`S_TYPE};
    //           ...
    //       }
    //   endgroup
    //
    //   function void sample_coverage();
    //       cg_imm_src.sample();
    //   endfunction
    // ─────────────────────────────────────────────────────────
    virtual function void sample_coverage();
        `uvm_fatal("BASE_COV",
            "sample_coverage() MUST be overridden in block coverage")
    endfunction

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE — print coverage summary
    // Identical for ALL 20 coverage classes
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        `uvm_info("COV_REPORT", $sformatf(
            "\n========================================\
             \n  COVERAGE REPORT\
             \n  Block          : %s\
             \n  Samples taken  : %0d\
             \n  Functional Cov : %0.2f%%\
             \n========================================",
            get_parent().get_full_name(),
            sample_count,
            $get_coverage()
        ), UVM_LOW)
    endfunction

endclass

`endif // RISCV_BASE_COVERAGE_SV
