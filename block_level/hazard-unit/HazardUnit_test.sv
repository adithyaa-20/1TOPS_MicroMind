`ifndef HAZARD_TEST_SV
`define HAZARD_TEST_SV

// ============================================================
// FILE    : HazardUnit_test.sv
// BLOCK   : Hazard Unit
// PURPOSE : UVM tests. All extend hazard_base_test.
//   group tests  : sanity, directed, random, constrained, corner,
//                  error, stress, bcov, regression
//   single tests : 22 new tests (CSR hazard, load-use, control
//                  priority, forwarding)
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

`define HZ_START(SEQT, NAME) SEQT::type_id::create(NAME).start(env.agt.sqr);

// one-sequence test class
`define HZ_DEF_TEST(TNAME, SEQT) \
class TNAME extends hazard_base_test; \
    `uvm_component_utils(TNAME) \
    function new(string name = `"TNAME`", uvm_component parent = null); \
        super.new(name, parent); \
    endfunction \
    task run_phase(uvm_phase phase); \
        SEQT s = SEQT::type_id::create("s"); \
        phase.raise_objection(this); \
        s.start(env.agt.sqr); \
        phase.drop_objection(this); \
    endtask \
endclass : TNAME

// ============================================================
// BASE TEST
// ============================================================
class hazard_base_test extends uvm_test;

    `uvm_component_utils(hazard_base_test)

    hazard_env env;

    function new(string name = "hazard_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        uvm_top.set_timeout(2_000_000_000);   // raised: tests now run far more items
        env = hazard_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        `uvm_info("HAZARD_TEST", "UVM Component Topology:", UVM_LOW)
        uvm_top.print_topology();
    endfunction

    virtual task run_phase(uvm_phase phase);
        `uvm_fatal("HAZARD_BASE_TEST", "run_phase() must be overridden in a concrete test")
    endtask

    function void report_phase(uvm_phase phase);
        uvm_report_server svr;
        int unsigned errs, fatals;
        svr    = uvm_report_server::get_server();
        errs   = svr.get_severity_count(UVM_ERROR);
        fatals = svr.get_severity_count(UVM_FATAL);
        if (errs == 0 && fatals == 0)
            `uvm_info("HAZARD_TEST", $sformatf("TEST RESULT : PASSED  (%s)", get_full_name()), UVM_LOW)
        else
            `uvm_info("HAZARD_TEST", $sformatf(
                "TEST RESULT : FAILED  Errors=%0d Fatals=%0d", errs, fatals), UVM_LOW)
    endfunction

endclass : hazard_base_test

// ============================================================
// GROUP TESTS (list items 1-37)
// ============================================================
`HZ_DEF_TEST(hazard_sanity_test,     hazard_sanity_seq)
`HZ_DEF_TEST(hazard_regression_test, hazard_regression_seq)

class hazard_directed_test extends hazard_base_test;
    `uvm_component_utils(hazard_directed_test)
    function new(string name = "hazard_directed_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `HZ_START(hazard_tcd01_no_hazard_seq,"td01")      `HZ_START(hazard_tcd02_trap_flush_seq,"td02")
        `HZ_START(hazard_tcd03_branch_flush_seq,"td03")   `HZ_START(hazard_tcd04_mdbusy_seq,"td04")
        `HZ_START(hazard_tcd05_loaduse_rs1_seq,"td05")    `HZ_START(hazard_tcd06_loaduse_rs2_seq,"td06")
        `HZ_START(hazard_tcd07_stalli_seq,"td07")         `HZ_START(hazard_tcd08_stalld_seq,"td08")
        `HZ_START(hazard_tcd09_buffer_seq,"td09")         `HZ_START(hazard_tcd10_fw1_seq,"td10")
        `HZ_START(hazard_tcd11_fw2_seq,"td11")            `HZ_START(hazard_tcd12_fw_both_seq,"td12")
        `HZ_START(hazard_tcd13_x0_no_hazard_seq,"td13")   `HZ_START(hazard_tcd14_x0_no_fwd_seq,"td14")
        `HZ_START(hazard_tcd15_no_fwd_load_seq,"td15")    `HZ_START(hazard_tcd16_mdreq_seq,"td16")
        `HZ_START(hazard_tcd17_loaduse_stalld_seq,"td17") `HZ_START(hazard_tcd18_loaduse_stalld_drop_seq,"td18")
        phase.drop_objection(this);
    endtask
endclass : hazard_directed_test

class hazard_random_test extends hazard_base_test;
    `uvm_component_utils(hazard_random_test)
    function new(string name = "hazard_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `HZ_START(hazard_tcr01_full_random_seq,"tr01")
        `HZ_START(hazard_tcr02_pcsrc_sweep_seq,"tr02")
        phase.drop_objection(this);
    endtask
endclass : hazard_random_test

class hazard_constrained_test extends hazard_base_test;
    `uvm_component_utils(hazard_constrained_test)
    function new(string name = "hazard_constrained_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `HZ_START(hazard_tccr01_weighted_flush_seq,"tcr01")
        `HZ_START(hazard_tccr02_loaduse_stress_seq,"tcr02")
        `HZ_START(hazard_tccr03_fwd_no_load_seq,"tcr03")
        `HZ_START(hazard_tccr04_sim_stalls_seq,"tcr04")
        `HZ_START(hazard_tccr05_mdbusy_loaduse_seq,"tcr05")
        phase.drop_objection(this);
    endtask
endclass : hazard_constrained_test

class hazard_corner_test extends hazard_base_test;
    `uvm_component_utils(hazard_corner_test)
    function new(string name = "hazard_corner_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `HZ_START(hazard_tccc01_allzero_seq,"tcc01")      `HZ_START(hazard_tccc02_allctrl_one_seq,"tcc02")
        `HZ_START(hazard_tccc03_rd_ie_max_seq,"tcc03")    `HZ_START(hazard_tccc04_both_rs_match_seq,"tcc04")
        `HZ_START(hazard_tccc05_trap_mdbusy_seq,"tcc05")  `HZ_START(hazard_tccc06_buf_stalld_seq,"tcc06")
        `HZ_START(hazard_tccc07_pcsrc_sweep_seq,"tcc07")
        phase.drop_objection(this);
    endtask
endclass : hazard_corner_test

class hazard_error_test extends hazard_base_test;
    `uvm_component_utils(hazard_error_test)
    function new(string name = "hazard_error_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `HZ_START(hazard_tce01_undef_pcsrc_seq,"te01")
        `HZ_START(hazard_tce02_x_rd_ie_seq,"te02")
        `HZ_START(hazard_tce03_regwr0_no_fwd_seq,"te03")
        phase.drop_objection(this);
    endtask
endclass : hazard_error_test

class hazard_stress_test extends hazard_base_test;
    `uvm_component_utils(hazard_stress_test)
    function new(string name = "hazard_stress_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `HZ_START(hazard_tcst01_b2b_loaduse_seq,"tst01")
        `HZ_START(hazard_tcst02_rapid_flush_seq,"tst02")
        `HZ_START(hazard_tcst03_fwd_every_cycle_seq,"tst03")
        `HZ_START(hazard_tcst04_max_random_seq,"tst04")
        phase.drop_objection(this);
    endtask
endclass : hazard_stress_test

class hazard_bcov_test extends hazard_base_test;
    `uvm_component_utils(hazard_bcov_test)
    function new(string name = "hazard_bcov_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `HZ_START(hazard_bcov01_priority_isolation_seq,"bcov01")
        `HZ_START(hazard_bcov02_preemption_seq,"bcov02")
        `HZ_START(hazard_bcov03_loaduse_subexpr_seq,"bcov03")
        `HZ_START(hazard_bcov04_forwarding_subexpr_seq,"bcov04")
        `HZ_START(hazard_bcov05_pcsrc_branch_seq,"bcov05")
        `HZ_START(hazard_bcov06_shortcircuit_seq,"bcov06")
        `HZ_START(hazard_bcov07_trap_pcsrc_cross_seq,"bcov07")
        `HZ_START(hazard_bcov08_csr_raw_hazard_seq,"bcov08")
        `HZ_START(hazard_bcov09_priority_swap_seq,"bcov09")
        `HZ_START(hazard_bcov10_toggle_sweep_seq,"bcov10")
        phase.drop_objection(this);
    endtask
endclass : hazard_bcov_test

// ============================================================
// NEW TESTS (list items 38-59)
// ============================================================
`HZ_DEF_TEST(hazard_csr_same_addr_raw_test,       hazard_csr_same_addr_raw_seq)
`HZ_DEF_TEST(hazard_csr_same_addr_waw_test,       hazard_csr_same_addr_waw_seq)
`HZ_DEF_TEST(hazard_csr_different_addr_test,      hazard_csr_different_addr_seq)
`HZ_DEF_TEST(hazard_csr_ie_write_enable_test,     hazard_csr_ie_write_enable_seq)
`HZ_DEF_TEST(hazard_csr_id_enable_test,           hazard_csr_id_enable_seq)
`HZ_DEF_TEST(hazard_csr_raw_gpr_overlap_test,     hazard_csr_raw_gpr_overlap_seq)
`HZ_DEF_TEST(hazard_csr_imm_gpr_hazard_test,      hazard_csr_imm_gpr_hazard_seq)
`HZ_DEF_TEST(hazard_csr_release_after_commit_test, hazard_csr_release_after_commit_seq)
`HZ_DEF_TEST(hazard_loaduse_stall_d_high_test,    hazard_loaduse_stall_d_high_seq)
`HZ_DEF_TEST(hazard_loaduse_stall_d_low_test,     hazard_loaduse_stall_d_low_seq)
`HZ_DEF_TEST(hazard_loaduse_rs1_rs2_test,         hazard_loaduse_rs1_rs2_seq)
`HZ_DEF_TEST(hazard_loaduse_no_regwr_test,        hazard_loaduse_no_regwr_seq)
`HZ_DEF_TEST(hazard_loaduse_no_mem_read_test,     hazard_loaduse_no_mem_read_seq)
`HZ_DEF_TEST(hazard_branch_mdbusy_priority_test,  hazard_branch_mdbusy_priority_seq)
`HZ_DEF_TEST(hazard_trap_loaduse_priority_test,   hazard_trap_loaduse_priority_seq)
`HZ_DEF_TEST(hazard_pcsrc_flush_test,             hazard_pcsrc_flush_seq)
`HZ_DEF_TEST(hazard_control_flush_outputs_test,   hazard_control_flush_outputs_seq)
`HZ_DEF_TEST(hazard_fwd_md_busy_test,             hazard_fwd_md_busy_seq)
`HZ_DEF_TEST(hazard_fwd_use_rs_disable_test,      hazard_fwd_use_rs_disable_seq)
`HZ_DEF_TEST(hazard_fwd_mem_read_test,            hazard_fwd_mem_read_seq)
`HZ_DEF_TEST(hazard_fwd_regwr_disable_test,       hazard_fwd_regwr_disable_seq)
`HZ_DEF_TEST(hazard_fwd_x0_test,                  hazard_fwd_x0_seq)

`endif // HAZARD_TEST_SV
