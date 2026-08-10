//=====================================================================
// ExecuteStage test library.
//
// ex_base_test provides reset handling and env build; it also starts
// a default background AXI responder sequence (random timing, mostly
// OKAY) so that any pipeline-only sequence still gets sane AXI
// responses without every derived test having to wire that up by hand.
// Tests that need a specific AXI behavior (zero-wait, error-injection,
// etc.) override start_axi_bg().
//
// Run any test with:
//   +UVM_TESTNAME=<class name>
// e.g. +UVM_TESTNAME=ex_test_dir_alu_all_ops
//=====================================================================

class ex_base_test extends uvm_test;

    `uvm_component_utils(ex_base_test)

    ex_env env;
    virtual ExecuteStage_if.DRIVER      ex_drv_vif;
    virtual ExecuteStage_if.MONITOR     ex_mon_vif;
    virtual ExecuteStage_axi_if.RESPONDER axi_drv_vif;
    virtual ExecuteStage_axi_if.MONITOR   axi_mon_vif;
    virtual ExecuteStage_if              top_vif; // for reset drive

    function new(string name = "ex_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = ex_env::type_id::create("env", this);

        if (!uvm_config_db#(virtual ExecuteStage_if.DRIVER)::get(this, "", "ex_drv_vif", ex_drv_vif))
            `uvm_fatal("EX_TEST", "ex_drv_vif not set")
        if (!uvm_config_db#(virtual ExecuteStage_if.MONITOR)::get(this, "", "ex_mon_vif", ex_mon_vif))
            `uvm_fatal("EX_TEST", "ex_mon_vif not set")
        if (!uvm_config_db#(virtual ExecuteStage_axi_if.RESPONDER)::get(this, "", "axi_drv_vif", axi_drv_vif))
            `uvm_fatal("EX_TEST", "axi_drv_vif not set")
        if (!uvm_config_db#(virtual ExecuteStage_axi_if.MONITOR)::get(this, "", "axi_mon_vif", axi_mon_vif))
            `uvm_fatal("EX_TEST", "axi_mon_vif not set")

        uvm_config_db#(virtual ExecuteStage_if.DRIVER)::set(this, "env.ex_agt.drv", "vif", ex_drv_vif);
        uvm_config_db#(virtual ExecuteStage_if.MONITOR)::set(this, "env.ex_agt.mon", "vif", ex_mon_vif);
        uvm_config_db#(virtual ExecuteStage_axi_if.RESPONDER)::set(this, "env.axi_agt.drv", "vif", axi_drv_vif);
        uvm_config_db#(virtual ExecuteStage_axi_if.MONITOR)::set(this, "env.axi_agt.mon", "vif", axi_mon_vif);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        env.sb.model.reset();
        do_reset();
        fork
            start_axi_bg();
        join_none
        run_ex_seq();
        // allow any in-flight AXI/MulDiv activity to drain before ending
        repeat (32) @(posedge ex_mon_vif.clk);
        phase.drop_objection(this);
    endtask

    // ---- override points ----
    virtual task run_ex_seq();
        ex_sanity_seq seq = ex_sanity_seq::type_id::create("seq");
        seq.start(env.vseqr.ex_sqr);
    endtask

    virtual task start_axi_bg();
        ex_axi_random_timing_seq seq = ex_axi_random_timing_seq::type_id::create("seq");
        seq.max_latency = 8;
        seq.error_pct   = 5;
        seq.start(env.vseqr.axi_sqr);
    endtask

    task do_reset();
        // NOTE: assumes tb_top drives rst_n via a force/hierarchical
        // path or a dedicated reset interface bit; adjust the path
        // below to match tb_top's actual reset driver.
        `uvm_info("EX_TEST", "reset handled by ExecuteStage_tb_top; waiting for rst_n deassertion", UVM_LOW)
        wait (ex_mon_vif.rst_n === 1'b1);
        @(posedge ex_mon_vif.clk);
    endtask

endclass : ex_base_test


// =====================================================================
// TC-SAN-01
// =====================================================================
class ex_test_sanity extends ex_base_test;
    `uvm_component_utils(ex_test_sanity)
    function new(string name = "ex_test_sanity", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task run_ex_seq();
        ex_sanity_seq seq = ex_sanity_seq::type_id::create("seq");
        seq.start(env.vseqr.ex_sqr);
    endtask
endclass

// =====================================================================
// TC-DIR-01..09
// =====================================================================
`define EX_TEST(NAME, SEQCLASS) \
class NAME extends ex_base_test; \
    `uvm_component_utils(NAME) \
    function new(string name = `"NAME`", uvm_component parent = null); \
        super.new(name, parent); \
    endfunction \
    virtual task run_ex_seq(); \
        SEQCLASS seq = SEQCLASS::type_id::create("seq"); \
        seq.start(env.vseqr.ex_sqr); \
    endtask \
endclass

`EX_TEST(ex_test_dir_alu_all_ops,          ex_dir_alu_all_ops_seq)
`EX_TEST(ex_test_dir_branch_all_conditions, ex_dir_branch_all_conditions_seq)
`EX_TEST(ex_test_dir_fwd_toggle,           ex_dir_fwd_toggle_seq)
`EX_TEST(ex_test_dir_load_all_widths,      ex_dir_load_all_widths_seq)
`EX_TEST(ex_test_dir_store_all_widths,     ex_dir_store_all_widths_seq)
`EX_TEST(ex_test_dir_jalr,                 ex_dir_jalr_seq)
`EX_TEST(ex_test_dir_muldiv,               ex_dir_muldiv_seq)
`EX_TEST(ex_test_dir_result_mux,           ex_dir_result_mux_seq)
`EX_TEST(ex_test_dir_pc_src_priority,      ex_dir_pc_src_priority_seq)

`EX_TEST(ex_test_rnd_fully_random,         ex_random_full_seq)

`EX_TEST(ex_test_cr_muldiv_load_overlap,   ex_cr_muldiv_load_overlap_seq)
`EX_TEST(ex_test_cr_operand_boundary,      ex_cr_operand_boundary_seq)

`EX_TEST(ex_test_cor_alu_extremes,         ex_corner_alu_extremes_seq)
`EX_TEST(ex_test_cor_pc_wrap,              ex_corner_pc_wrap_seq)
`EX_TEST(ex_test_cor_jalr_alignments,      ex_corner_jalr_alignments_seq)
`EX_TEST(ex_test_cor_load_store_boundary,  ex_corner_load_store_boundary_seq)
`EX_TEST(ex_test_cor_muldiv_special,       ex_corner_muldiv_special_seq)
`EX_TEST(ex_test_cor_fw_axi_overlap,       ex_corner_fw_axi_overlap_seq)

`EX_TEST(ex_test_err_illegal_alu_ctrl,     ex_err_illegal_alu_ctrl_seq)
`EX_TEST(ex_test_err_illegal_result_src,   ex_err_illegal_result_src_seq)
`EX_TEST(ex_test_err_axi_protocol_violation, ex_err_axi_protocol_violation_seq)

`EX_TEST(ex_test_str_alu_no_bubbles,       ex_stress_alu_no_bubbles_seq)

`undef EX_TEST
// =====================================================================
// TC-CR-01 : cr_legal_opcode_stream -- needs vif so it can respect
// stall_d and stay in sync with the scoreboard's expected-value queue
// across load/store back-pressure.
// =====================================================================
class ex_test_cr_legal_opcode extends ex_base_test;
    `uvm_component_utils(ex_test_cr_legal_opcode)
    function new(string name = "ex_test_cr_legal_opcode", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task run_ex_seq();
        ex_cr_legal_opcode_seq seq = ex_cr_legal_opcode_seq::type_id::create("seq");
        seq.vif = ex_mon_vif;
        seq.start(env.vseqr.ex_sqr);
    endtask
endclass
// =====================================================================
// TC-RND-02 : random_axi_timing -- overrides start_axi_bg() for
// max-range random wait states/errors instead of the default profile.
// =====================================================================
class ex_test_rnd_axi_timing extends ex_base_test;
    `uvm_component_utils(ex_test_rnd_axi_timing)
    function new(string name = "ex_test_rnd_axi_timing", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task start_axi_bg();
        ex_axi_max_wait_seq seq = ex_axi_max_wait_seq::type_id::create("seq");
        seq.max_latency = 32;
        seq.start(env.vseqr.axi_sqr);
    endtask
    virtual task run_ex_seq();
        ex_random_axi_timing_seq seq = ex_random_axi_timing_seq::type_id::create("seq");
          seq.vif = ex_mon_vif;
        seq.start(env.vseqr.ex_sqr);
    endtask
endclass

// =====================================================================
// TC-ERR-03 : axi_error_response_injection -- forces SLVERR/DECERR
// alternately on every transaction.
// =====================================================================
class ex_test_err_axi_error extends ex_base_test;
    `uvm_component_utils(ex_test_err_axi_error)
    function new(string name = "ex_test_err_axi_error", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task start_axi_bg();
        ex_axi_error_inject_seq seq = ex_axi_error_inject_seq::type_id::create("seq");
        seq.start(env.vseqr.axi_sqr);
    endtask
    virtual task run_ex_seq();
        ex_err_axi_error_seq seq = ex_err_axi_error_seq::type_id::create("seq");
        seq.start(env.vseqr.ex_sqr);
    endtask
endclass

// =====================================================================
// TC-STR-02 : back_to_back_loads_max_rate -- zero-wait-state responder
// =====================================================================
class ex_test_str_loads_max_rate extends ex_base_test;
    `uvm_component_utils(ex_test_str_loads_max_rate)
    function new(string name = "ex_test_str_loads_max_rate", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task start_axi_bg();
        ex_axi_zero_wait_seq seq = ex_axi_zero_wait_seq::type_id::create("seq");
        seq.start(env.vseqr.axi_sqr);
    endtask
    virtual task run_ex_seq();
        ex_stress_loads_max_rate_seq seq = ex_stress_loads_max_rate_seq::type_id::create("seq");
        seq.start(env.vseqr.ex_sqr);
    endtask
endclass

// =====================================================================
// TC-STR-03 : back_to_back_muldiv_saturation -- hooks the monitor vif
// into the sequence so it can poll md_busy directly.
// =====================================================================
class ex_test_str_muldiv_saturation extends ex_base_test;
    `uvm_component_utils(ex_test_str_muldiv_saturation)
    function new(string name = "ex_test_str_muldiv_saturation", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task run_ex_seq();
        ex_stress_muldiv_saturation_seq seq = ex_stress_muldiv_saturation_seq::type_id::create("seq");
        seq.vif = ex_mon_vif;
        seq.start(env.vseqr.ex_sqr);
    endtask
endclass

// =====================================================================
// ex_regression_test -- convenience test that runs the Section 5.1
// sanity sequence followed by every directed TC in one invocation, for
// a quick smoke pass distinct from the per-TC tests above (full
// regression orchestration is expected to live in run.sh, looping
// +UVM_TESTNAME across all classes above).
// =====================================================================
class ex_regression_smoke_test extends ex_base_test;
    `uvm_component_utils(ex_regression_smoke_test)
    function new(string name = "ex_regression_smoke_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    virtual task run_ex_seq();
        ex_sanity_seq                    s0  = ex_sanity_seq::type_id::create("s0");
        ex_dir_alu_all_ops_seq           s1  = ex_dir_alu_all_ops_seq::type_id::create("s1");
        ex_dir_branch_all_conditions_seq s2  = ex_dir_branch_all_conditions_seq::type_id::create("s2");
        ex_dir_fwd_toggle_seq            s3  = ex_dir_fwd_toggle_seq::type_id::create("s3");
        ex_dir_jalr_seq                  s4  = ex_dir_jalr_seq::type_id::create("s4");
        ex_dir_result_mux_seq            s5  = ex_dir_result_mux_seq::type_id::create("s5");
        ex_dir_pc_src_priority_seq       s6  = ex_dir_pc_src_priority_seq::type_id::create("s6");

        s0.start(env.vseqr.ex_sqr);
        s1.start(env.vseqr.ex_sqr);
        s2.start(env.vseqr.ex_sqr);
        s3.start(env.vseqr.ex_sqr);
        s4.start(env.vseqr.ex_sqr);
        s5.start(env.vseqr.ex_sqr);
        s6.start(env.vseqr.ex_sqr);
    endtask
endclass

// =====================================================================
// TC-DIR-10 : load_all_widths_zerowait -- same directed load-width
// stimulus as TC-DIR-04, run against a zero-wait-state AXI background
// instead of the default randomized-latency one, so byte-lane/wstrb
// branches get hit at full throughput with no back-pressure.
// =====================================================================
class ex_test_dir_load_all_widths_v2 extends ex_base_test;
    `uvm_component_utils(ex_test_dir_load_all_widths_v2)
    function new(string name = "ex_test_dir_load_all_widths_v2", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task start_axi_bg();
        ex_axi_zero_wait_seq seq = ex_axi_zero_wait_seq::type_id::create("seq");
        seq.start(env.vseqr.axi_sqr);
    endtask
    virtual task run_ex_seq();
        ex_dir_load_all_widths_seq seq = ex_dir_load_all_widths_seq::type_id::create("seq");
        seq.start(env.vseqr.ex_sqr);
    endtask
endclass : ex_test_dir_load_all_widths_v2


// =====================================================================
// TC-DIR-11 : store_all_widths_errinj -- same directed store-width
// stimulus as TC-DIR-05, paired with the SLVERR/DECERR-injecting AXI
// sequence (from TC-ERR-03) instead of the default background.
// =====================================================================
class ex_test_dir_store_all_widths_v2 extends ex_base_test;
    `uvm_component_utils(ex_test_dir_store_all_widths_v2)
    function new(string name = "ex_test_dir_store_all_widths_v2", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task start_axi_bg();
        ex_axi_error_inject_seq seq = ex_axi_error_inject_seq::type_id::create("seq");
        seq.start(env.vseqr.axi_sqr);
    endtask
    virtual task run_ex_seq();
        ex_dir_store_all_widths_seq seq = ex_dir_store_all_widths_seq::type_id::create("seq");
        seq.start(env.vseqr.ex_sqr);
    endtask
endclass : ex_test_dir_store_all_widths_v2


// =====================================================================
// TC-COR-07 : load_store_addr_boundary_maxwait -- same boundary-address
// stimulus as TC-COR-04, paired with ex_axi_max_wait_seq (0..32 latency,
// from TC-RND-02) instead of the default 0..8 background.
// =====================================================================
class ex_test_cor_load_store_boundary_v2 extends ex_base_test;
    `uvm_component_utils(ex_test_cor_load_store_boundary_v2)
    function new(string name = "ex_test_cor_load_store_boundary_v2", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task start_axi_bg();
        ex_axi_max_wait_seq seq = ex_axi_max_wait_seq::type_id::create("seq");
        seq.max_latency = 32;
        seq.start(env.vseqr.axi_sqr);
    endtask
    virtual task run_ex_seq();
        ex_corner_load_store_boundary_seq seq = ex_corner_load_store_boundary_seq::type_id::create("seq");
        seq.start(env.vseqr.ex_sqr);
    endtask
endclass : ex_test_cor_load_store_boundary_v2


// =====================================================================
// TC-RND-03 : fully_random_inputs_zerowait -- same fully-random
// pipeline stimulus as TC-RND-01, run against a zero-wait AXI
// background instead of default random timing.
// =====================================================================
class ex_test_rnd_fully_random_v2 extends ex_base_test;
    `uvm_component_utils(ex_test_rnd_fully_random_v2)
    function new(string name = "ex_test_rnd_fully_random_v2", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task start_axi_bg();
        ex_axi_zero_wait_seq seq = ex_axi_zero_wait_seq::type_id::create("seq");
        seq.start(env.vseqr.axi_sqr);
    endtask
    virtual task run_ex_seq();
        ex_random_full_seq seq = ex_random_full_seq::type_id::create("seq");
        seq.start(env.vseqr.ex_sqr);
    endtask
endclass : ex_test_rnd_fully_random_v2


// =====================================================================
// TC-STR-04 : muldiv_saturation_then_loads_max_rate -- runs the
// muldiv-saturation sequence (TC-STR-03) immediately followed by the
// max-rate-loads sequence (TC-STR-02) in the same test, both against
// zero-wait AXI, so a load stream lands right as the last MulDiv op's
// md_busy deasserts.
// =====================================================================
class ex_test_str_muldiv_loads_combo extends ex_base_test;
    `uvm_component_utils(ex_test_str_muldiv_loads_combo)
    function new(string name = "ex_test_str_muldiv_loads_combo", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task start_axi_bg();
        ex_axi_zero_wait_seq seq = ex_axi_zero_wait_seq::type_id::create("seq");
        seq.start(env.vseqr.axi_sqr);
    endtask
    virtual task run_ex_seq();
        ex_stress_muldiv_saturation_seq md_seq = ex_stress_muldiv_saturation_seq::type_id::create("md_seq");
        ex_stress_loads_max_rate_seq    ld_seq = ex_stress_loads_max_rate_seq::type_id::create("ld_seq");
        md_seq.vif = ex_mon_vif;
        md_seq.num_ops   = 100;  // shorter than standalone TC-STR-03
        ld_seq.num_loads = 500;  // shorter than standalone TC-STR-02
        md_seq.start(env.vseqr.ex_sqr);
        // no idle gap on purpose -- loads land right after the last
        // MulDiv op's md_busy deassertion
        ld_seq.start(env.vseqr.ex_sqr);
    endtask
endclass : ex_test_str_muldiv_loads_combo


// =====================================================================
// TC-DIR-12 : branch_closure -- pairs ex_dir_branch_closure_seq with
// the SLVERR/DECERR-alternating AXI background so the AXI-fault x
// width cross (parts 3a/3b of the sequence) actually sees faulting
// responses instead of the default mostly-OKAY background.
// =====================================================================
class ex_test_dir_branch_closure extends ex_base_test;
    `uvm_component_utils(ex_test_dir_branch_closure)
    function new(string name = "ex_test_dir_branch_closure", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    virtual task start_axi_bg();
        ex_axi_error_inject_seq seq = ex_axi_error_inject_seq::type_id::create("seq");
        seq.start(env.vseqr.axi_sqr);
    endtask
    virtual task run_ex_seq();
        ex_dir_branch_closure_seq seq = ex_dir_branch_closure_seq::type_id::create("seq");
        seq.start(env.vseqr.ex_sqr);
    endtask
endclass : ex_test_dir_branch_closure
