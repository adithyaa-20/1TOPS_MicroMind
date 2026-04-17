`ifndef RISCV_BASE_TEST_SV
`define RISCV_BASE_TEST_SV

// ============================================================
// FILE    : riscv_base_test.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : Base test — top of UVM hierarchy
//           Creates env, prints topology, generates report
//           All 20 blocks extend this
//           Each block only adds run_phase() with sequence
//
// USAGE:
//   class ext_directed_test extends riscv_base_test #(ext_env);
//       task run_phase(uvm_phase phase);
//           ext_directed_seq seq;
//           seq = ext_directed_seq::type_id::create("seq");
//           phase.raise_objection(this);
//               seq.start(env.agt.sqr);
//           phase.drop_objection(this);
//       endtask
//   endclass
// ============================================================

class riscv_base_test #(
    type ENV = riscv_base_env #()
) extends uvm_test;

    // Environment handle
    ENV env;

    `uvm_component_param_utils(riscv_base_test #(ENV))

    // ─────────────────────────────────────────────────────────
    // CONSTRUCTOR
    // ─────────────────────────────────────────────────────────
    function new(string name = "riscv_base_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE — create environment
    // Identical for ALL 20 block base tests
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = ENV::type_id::create("env", this);
        `uvm_info("BASE_TEST",
            $sformatf("Test %s: env created", get_full_name()),
            UVM_HIGH)
    endfunction

    // ─────────────────────────────────────────────────────────
    // END OF ELABORATION — print complete UVM hierarchy tree
    // Runs after build+connect phases complete
    // Useful to confirm all components connected correctly
    // ─────────────────────────────────────────────────────────
    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        `uvm_info("BASE_TEST", "UVM Component Topology:", UVM_LOW)
        uvm_top.print_topology();
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — MUST be overridden by functional tests
    // Base implementation just warns if not overridden
    // ─────────────────────────────────────────────────────────
    task run_phase(uvm_phase phase);
        `uvm_fatal("BASE_TEST",
            "run_phase() MUST be overridden in functional test")
    endtask

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE — final PASS/FAIL verdict
    // Checks UVM error count — identical for ALL 20 test suites
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        uvm_report_server svr;
        int unsigned err_count;
        int unsigned fatal_count;

        svr         = uvm_report_server::get_server();
        err_count   = svr.get_severity_count(UVM_ERROR);
        fatal_count = svr.get_severity_count(UVM_FATAL);

        if (err_count == 0 && fatal_count == 0) begin
            `uvm_info("BASE_TEST", $sformatf(
                "\n========================================\
                 \n  TEST RESULT : PASSED\
                 \n  Test        : %s\
                 \n  Errors      : %0d\
                 \n  Fatals      : %0d\
                 \n========================================",
                get_full_name(), err_count, fatal_count
            ), UVM_LOW)
        end
        else begin
            `uvm_info("BASE_TEST", $sformatf(
                "\n========================================\
                 \n  TEST RESULT : FAILED\
                 \n  Test        : %s\
                 \n  Errors      : %0d\
                 \n  Fatals      : %0d\
                 \n========================================",
                get_full_name(), err_count, fatal_count
            ), UVM_LOW)
        end
    endfunction

endclass

`endif // RISCV_BASE_TEST_SV
