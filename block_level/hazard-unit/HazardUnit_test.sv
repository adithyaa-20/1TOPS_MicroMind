`ifndef HAZARD_TEST_SV
`define HAZARD_TEST_SV

// ============================================================
// FILE    : HazardUnit_test.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Hazard Unit
// PURPOSE : UVM test classes for the HazardUnit.
//           All tests extend hazard_base_test which creates the
//           hazard_env and sets up the virtual interface.
//
//   hazard_base_test            (base, creates env)
//     hazard_sanity_test        (TC-S01)
//     hazard_directed_test      (TC-D01..TC-D15)
//     hazard_random_test        (TC-R01..TC-R02)
//     hazard_constrained_test   (TC-CR01..TC-CR05)
//     hazard_corner_test        (TC-CC01..TC-CC07)
//     hazard_error_test         (TC-E01..TC-E03)
//     hazard_stress_test        (TC-ST01..TC-ST04)
//     hazard_regression_test    (all TCs via hazard_regression_seq)
// ============================================================

`include "uvm_macros.svh"
import uvm_pkg::*;

// ============================================================
// HAZARD BASE TEST
// ============================================================
class hazard_base_test extends uvm_test;

    `uvm_component_utils(hazard_base_test)

    hazard_env env;

    function new(string name = "hazard_base_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        uvm_top.set_timeout(5_000_000);
        env = hazard_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        `uvm_info("HAZARD_TEST", "UVM Component Topology:", UVM_LOW)
        uvm_top.print_topology();
    endfunction

    virtual task run_phase(uvm_phase phase);
        `uvm_fatal("HAZARD_BASE_TEST",
            "run_phase() must be overridden in a concrete test")
    endtask

    function void report_phase(uvm_phase phase);
        uvm_report_server svr;
        int unsigned errs, fatals;
        svr    = uvm_report_server::get_server();
        errs   = svr.get_severity_count(UVM_ERROR);
        fatals = svr.get_severity_count(UVM_FATAL);
        if (errs == 0 && fatals == 0)
            `uvm_info("HAZARD_TEST", $sformatf(
                "\n╔══════════════════════════════╗\
                 \n║  TEST RESULT : PASSED        ║\
                 \n║  Test : %-20s  ║\
                 \n╚══════════════════════════════╝", get_full_name()), UVM_LOW)
        else
            `uvm_info("HAZARD_TEST", $sformatf(
                "\n╔══════════════════════════════╗\
                 \n║  TEST RESULT : FAILED        ║\
                 \n║  Errors : %-5d Fatals: %-5d ║\
                 \n╚══════════════════════════════╝", errs, fatals), UVM_LOW)
    endfunction

endclass : hazard_base_test

// ============================================================
// SANITY TEST — TC-S01
// ============================================================
class hazard_sanity_test extends hazard_base_test;
    `uvm_component_utils(hazard_sanity_test)
    function new(string name="hazard_sanity_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        hazard_sanity_seq seq;
        seq = hazard_sanity_seq::type_id::create("seq");
        phase.raise_objection(this);
        seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass : hazard_sanity_test

// ============================================================
// DIRECTED TEST — TC-D01..TC-D15
// ============================================================
class hazard_directed_test extends hazard_base_test;
    `uvm_component_utils(hazard_directed_test)
    function new(string name="hazard_directed_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `uvm_info("DIR_TEST","Starting directed tests TC-D01..TC-D15",UVM_LOW)
        hazard_tcd01_no_hazard_seq::type_id::create("td01").start(env.agt.sqr);
        hazard_tcd02_trap_flush_seq::type_id::create("td02").start(env.agt.sqr);
        hazard_tcd03_branch_flush_seq::type_id::create("td03").start(env.agt.sqr);
        hazard_tcd04_mdbusy_seq::type_id::create("td04").start(env.agt.sqr);
        hazard_tcd05_loaduse_rs1_seq::type_id::create("td05").start(env.agt.sqr);
        hazard_tcd06_loaduse_rs2_seq::type_id::create("td06").start(env.agt.sqr);
        hazard_tcd07_stalli_seq::type_id::create("td07").start(env.agt.sqr);
        hazard_tcd08_stalld_seq::type_id::create("td08").start(env.agt.sqr);
        hazard_tcd09_buffer_seq::type_id::create("td09").start(env.agt.sqr);
        hazard_tcd10_fw1_seq::type_id::create("td10").start(env.agt.sqr);
        hazard_tcd11_fw2_seq::type_id::create("td11").start(env.agt.sqr);
        hazard_tcd12_fw_both_seq::type_id::create("td12").start(env.agt.sqr);
        hazard_tcd13_x0_no_hazard_seq::type_id::create("td13").start(env.agt.sqr);
        hazard_tcd14_x0_no_fwd_seq::type_id::create("td14").start(env.agt.sqr);
        hazard_tcd15_no_fwd_load_seq::type_id::create("td15").start(env.agt.sqr);
        `uvm_info("DIR_TEST","Directed DONE",UVM_LOW)
        phase.drop_objection(this);
    endtask
endclass : hazard_directed_test

// ============================================================
// RANDOM TEST — TC-R01..TC-R02
// ============================================================
class hazard_random_test extends hazard_base_test;
    `uvm_component_utils(hazard_random_test)
    function new(string name="hazard_random_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        begin
            hazard_tcr01_full_random_seq s;
            s = hazard_tcr01_full_random_seq::type_id::create("tr01");
            s.num_tx = 10000; s.start(env.agt.sqr);
        end
        begin
            hazard_tcr02_pcsrc_sweep_seq s;
            s = hazard_tcr02_pcsrc_sweep_seq::type_id::create("tr02");
            s.num_tx = 1000; s.start(env.agt.sqr);
        end
        phase.drop_objection(this);
    endtask
endclass : hazard_random_test

// ============================================================
// CONSTRAINED RANDOM TEST — TC-CR01..TC-CR05
// ============================================================
class hazard_constrained_test extends hazard_base_test;
    `uvm_component_utils(hazard_constrained_test)
    function new(string name="hazard_constrained_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        begin
            hazard_tccr01_weighted_flush_seq s;
            s = hazard_tccr01_weighted_flush_seq::type_id::create("tcr01");
            s.num_tx = 2000; s.start(env.agt.sqr);
        end
        begin
            hazard_tccr02_loaduse_stress_seq s;
            s = hazard_tccr02_loaduse_stress_seq::type_id::create("tcr02");
            s.num_tx = 500; s.start(env.agt.sqr);
        end
        begin
            hazard_tccr03_fwd_no_load_seq s;
            s = hazard_tccr03_fwd_no_load_seq::type_id::create("tcr03");
            s.num_tx = 500; s.start(env.agt.sqr);
        end
        begin
            hazard_tccr04_sim_stalls_seq s;
            s = hazard_tccr04_sim_stalls_seq::type_id::create("tcr04");
            s.num_tx = 500; s.start(env.agt.sqr);
        end
        begin
            hazard_tccr05_mdbusy_loaduse_seq s;
            s = hazard_tccr05_mdbusy_loaduse_seq::type_id::create("tcr05");
            s.num_tx = 200; s.start(env.agt.sqr);
        end
        phase.drop_objection(this);
    endtask
endclass : hazard_constrained_test

// ============================================================
// CORNER CASE TEST — TC-CC01..TC-CC07
// ============================================================
class hazard_corner_test extends hazard_base_test;
    `uvm_component_utils(hazard_corner_test)
    function new(string name="hazard_corner_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        hazard_tccc01_allzero_seq::type_id::create("tcc01").start(env.agt.sqr);
        hazard_tccc02_allctrl_one_seq::type_id::create("tcc02").start(env.agt.sqr);
        hazard_tccc03_rd_ie_max_seq::type_id::create("tcc03").start(env.agt.sqr);
        hazard_tccc04_both_rs_match_seq::type_id::create("tcc04").start(env.agt.sqr);
        hazard_tccc05_trap_mdbusy_seq::type_id::create("tcc05").start(env.agt.sqr);
        hazard_tccc06_buf_stalld_seq::type_id::create("tcc06").start(env.agt.sqr);
        hazard_tccc07_pcsrc_sweep_seq::type_id::create("tcc07").start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass : hazard_corner_test

// ============================================================
// ERROR / ILLEGAL TEST — TC-E01..TC-E03
// ============================================================
class hazard_error_test extends hazard_base_test;
    `uvm_component_utils(hazard_error_test)
    function new(string name="hazard_error_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        hazard_tce01_undef_pcsrc_seq::type_id::create("te01").start(env.agt.sqr);
        hazard_tce02_x_rd_ie_seq::type_id::create("te02").start(env.agt.sqr);
        hazard_tce03_regwr0_no_fwd_seq::type_id::create("te03").start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass : hazard_error_test

// ============================================================
// STRESS TEST — TC-ST01..TC-ST04
// ============================================================
class hazard_stress_test extends hazard_base_test;
    `uvm_component_utils(hazard_stress_test)
    function new(string name="hazard_stress_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        begin
            hazard_tcst01_b2b_loaduse_seq s;
            s = hazard_tcst01_b2b_loaduse_seq::type_id::create("tst01");
            s.num_cycles = 500; s.start(env.agt.sqr);
        end
        begin
            hazard_tcst02_rapid_flush_seq s;
            s = hazard_tcst02_rapid_flush_seq::type_id::create("tst02");
            s.num_cycles = 200; s.start(env.agt.sqr);
        end
        begin
            hazard_tcst03_fwd_every_cycle_seq s;
            s = hazard_tcst03_fwd_every_cycle_seq::type_id::create("tst03");
            s.num_cycles = 300; s.start(env.agt.sqr);
        end
        begin
            hazard_tcst04_max_random_seq s;
            s = hazard_tcst04_max_random_seq::type_id::create("tst04");
            s.num_tx = 100000; s.start(env.agt.sqr);
        end
        phase.drop_objection(this);
    endtask
endclass : hazard_stress_test

// ============================================================
// FULL REGRESSION TEST — runs hazard_regression_seq (all TCs)
// ============================================================
class hazard_regression_test extends hazard_base_test;
    `uvm_component_utils(hazard_regression_test)
    function new(string name="hazard_regression_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        hazard_regression_seq seq;
        seq = hazard_regression_seq::type_id::create("regr_seq");
        phase.raise_objection(this);
        seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass : hazard_regression_test

`endif // HAZARD_TEST_SV
