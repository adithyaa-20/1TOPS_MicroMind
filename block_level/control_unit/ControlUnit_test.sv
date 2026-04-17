`ifndef CU_TEST_SV
`define CU_TEST_SV

// ============================================================
// FILE    : cu_test.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// BLOCK   : Control Unit
// PURPOSE : UVM test classes for the Control Unit.
//           All tests extend cu_base_test which creates the
//           cu_env and sets up the virtual interface.
//
//           Test hierarchy:
//             cu_base_test            (base, creates env)
//               cu_sanity_test        (TC-001)
//               cu_directed_test      (TC-101..TC-120)
//               cu_random_test        (TC-201..TC-202)
//               cu_constrained_test   (TC-301..TC-305)
//               cu_corner_test        (TC-401..TC-406)
//               cu_error_test         (TC-501..TC-504)
//               cu_stress_test        (TC-601..TC-603)
//               cu_regression_test    (all TCs via cu_regression_seq)
// ============================================================

// ============================================================
// CU BASE TEST — creates env, registers vif, prints topology
// ============================================================
class cu_base_test extends uvm_test;

    `uvm_component_utils(cu_base_test)

    cu_env env;

    function new(string name = "cu_base_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // ─────────────────────────────────────────────────────────
    // BUILD PHASE — create environment
    // ─────────────────────────────────────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        uvm_top.set_timeout(1_000_000);
       	env = cu_env::type_id::create("env", this);
    endfunction

    // ─────────────────────────────────────────────────────────
    // END OF ELABORATION — print topology
    // ─────────────────────────────────────────────────────────
    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        `uvm_info("CU_TEST", "UVM Component Topology:", UVM_LOW)
        uvm_top.print_topology();
    endfunction

    // ─────────────────────────────────────────────────────────
    // RUN PHASE — override in each concrete test
    // ─────────────────────────────────────────────────────────
    virtual task run_phase(uvm_phase phase);
        `uvm_fatal("CU_BASE_TEST",
            "run_phase() must be overridden in a concrete test")
    endtask

    // ─────────────────────────────────────────────────────────
    // REPORT PHASE — unified PASS/FAIL verdict
    // ─────────────────────────────────────────────────────────
    function void report_phase(uvm_phase phase);
        uvm_report_server svr;
        int unsigned errs, fatals;
        svr    = uvm_report_server::get_server();
        errs   = svr.get_severity_count(UVM_ERROR);
        fatals = svr.get_severity_count(UVM_FATAL);
        if (errs == 0 && fatals == 0)
            `uvm_info("CU_TEST", $sformatf(
                "\n╔══════════════════════════════╗\
                 \n║  TEST RESULT : PASSED        ║\
                 \n║  Test : %-20s  ║\
                 \n╚══════════════════════════════╝", get_full_name()), UVM_LOW)
        else
            `uvm_info("CU_TEST", $sformatf(
                "\n╔══════════════════════════════╗\
                 \n║  TEST RESULT : FAILED        ║\
                 \n║  Errors : %-5d Fatals: %-5d ║\
                 \n╚══════════════════════════════╝", errs, fatals), UVM_LOW)
    endfunction

endclass : cu_base_test

// ============================================================
// SANITY TEST — TC-001
// ============================================================
class cu_sanity_test extends cu_base_test;
    `uvm_component_utils(cu_sanity_test)
    function new(string name="cu_sanity_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        cu_sanity_seq seq;
        seq = cu_sanity_seq::type_id::create("seq");
        phase.raise_objection(this);
        seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass : cu_sanity_test

// ============================================================
// DIRECTED TEST — TC-101..TC-120 (runs all directed sequences)
// ============================================================
class cu_directed_test extends cu_base_test;
    `uvm_component_utils(cu_directed_test)
    function new(string name="cu_directed_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `uvm_info("CU_DIR_TEST","Starting directed tests TC-101..TC-120",UVM_LOW)
        run_seq(cu_tc101_rtype_add_seq::type_id::create("tc101"), phase);
        run_seq(cu_tc102_rtype_sub_seq::type_id::create("tc102"), phase);
        run_seq(cu_tc103_rtype_sll_seq::type_id::create("tc103"), phase);
        run_seq(cu_tc104_rtype_srl_sra_seq::type_id::create("tc104"), phase);
        run_seq(cu_tc105_mext_mul_seq::type_id::create("tc105"), phase);
        run_seq(cu_tc106_mext_sweep_seq::type_id::create("tc106"), phase);
        run_seq(cu_tc107_addi_seq::type_id::create("tc107"), phase);
        run_seq(cu_tc108_srli_srai_seq::type_id::create("tc108"), phase);
        run_seq(cu_tc109_itype_sweep_seq::type_id::create("tc109"), phase);
        run_seq(cu_tc110_load_seq::type_id::create("tc110"), phase);
        run_seq(cu_tc111_store_seq::type_id::create("tc111"), phase);
        run_seq(cu_tc112_branch_seq::type_id::create("tc112"), phase);
        run_seq(cu_tc113_branch_u_seq::type_id::create("tc113"), phase);
        run_seq(cu_tc114_lui_seq::type_id::create("tc114"), phase);
        run_seq(cu_tc115_auipc_seq::type_id::create("tc115"), phase);
        run_seq(cu_tc116_jal_seq::type_id::create("tc116"), phase);
        run_seq(cu_tc117_jalr_seq::type_id::create("tc117"), phase);
        run_seq(cu_tc118_opcode_id_seq::type_id::create("tc118"), phase);
        run_seq(cu_tc119_fn3_id_seq::type_id::create("tc119"), phase);
        run_seq(cu_tc120_mem_mutex_seq::type_id::create("tc120"), phase);
        `uvm_info("CU_DIR_TEST","Directed tests DONE",UVM_LOW)
        phase.drop_objection(this);
    endtask
    task run_seq(uvm_sequence_base seq, uvm_phase phase);
        seq.start(env.agt.sqr);
    endtask
endclass : cu_directed_test

// ============================================================
// RANDOM TEST — TC-201..TC-202
// ============================================================
class cu_random_test extends cu_base_test;
    `uvm_component_utils(cu_random_test)
    function new(string name="cu_random_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        cu_tc201_full_random_seq s201;
        cu_tc202_rtype_random_seq s202;
        phase.raise_objection(this);
        s201 = cu_tc201_full_random_seq::type_id::create("tc201");
        s201.num_tx = 5000;
        s201.start(env.agt.sqr);
        s202 = cu_tc202_rtype_random_seq::type_id::create("tc202");
        s202.num_tx = 2000;
        s202.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass : cu_random_test

// ============================================================
// CONSTRAINED RANDOM TEST — TC-301..TC-305
// ============================================================
class cu_constrained_test extends cu_base_test;
    `uvm_component_utils(cu_constrained_test)
    function new(string name="cu_constrained_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        begin
            cu_tc301_weighted_seq s;
            s = cu_tc301_weighted_seq::type_id::create("tc301");
            s.num_tx = 10000; s.start(env.agt.sqr);
        end
        begin
            cu_tc302_mext_focus_seq s;
            s = cu_tc302_mext_focus_seq::type_id::create("tc302");
            s.num_tx = 500; s.start(env.agt.sqr);
        end
        begin
            cu_tc303_ls_pair_seq s;
            s = cu_tc303_ls_pair_seq::type_id::create("tc303");
            s.num_pairs = 500; s.start(env.agt.sqr);
        end
        begin
            cu_tc304_branch_cov_seq s;
            s = cu_tc304_branch_cov_seq::type_id::create("tc304");
	    s.num_tx = 500; 
	    s.start(env.agt.sqr);
	end
        begin
	    cu_tc305_jalr_fn3_nr0_seq s;
            s = cu_tc305_jalr_fn3_nr0_seq::type_id::create("tc305");
            s.num_tx = 200; s.start(env.agt.sqr);
        end
        phase.drop_objection(this);
    endtask
endclass : cu_constrained_test

// ============================================================
// CORNER CASE TEST — TC-401..TC-406
// ============================================================
class cu_corner_test extends cu_base_test;
    `uvm_component_utils(cu_corner_test)
    function new(string name="cu_corner_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        cu_tc401_allzero_seq::type_id::create("tc401").start(env.agt.sqr);
        cu_tc402_allones_seq::type_id::create("tc402").start(env.agt.sqr);
        cu_tc403_opcode_sweep_seq::type_id::create("tc403").start(env.agt.sqr);
        cu_tc404_remu_edge_seq::type_id::create("tc404").start(env.agt.sqr);
        cu_tc405_jalr_boundary_seq::type_id::create("tc405").start(env.agt.sqr);
        cu_tc406_store_use_rs2_seq::type_id::create("tc406").start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass : cu_corner_test

// ============================================================
// ERROR / ILLEGAL TEST — TC-501..TC-504
// ============================================================
class cu_error_test extends cu_base_test;
    `uvm_component_utils(cu_error_test)
    function new(string name="cu_error_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        begin
            cu_tc501_illegal_opc_seq s;
            s = cu_tc501_illegal_opc_seq::type_id::create("tc501");
            s.num_tx = 100; s.start(env.agt.sqr);
        end
        begin
            cu_tc502_undef_fn3_seq s;
            s = cu_tc502_undef_fn3_seq::type_id::create("tc502");
            s.num_tx = 50; s.start(env.agt.sqr);
        end
        cu_tc503_jalr_bad_fn3_seq::type_id::create("tc503").start(env.agt.sqr);
        begin
            cu_tc504_itype_bad_fn7_seq s;
            s = cu_tc504_itype_bad_fn7_seq::type_id::create("tc504");
            s.num_tx = 50; s.start(env.agt.sqr);
        end
        phase.drop_objection(this);
    endtask
endclass : cu_error_test

// ============================================================
// STRESS TEST — TC-601..TC-603
// ============================================================
class cu_stress_test extends cu_base_test;
    `uvm_component_utils(cu_stress_test)
    function new(string name="cu_stress_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        begin
            cu_tc601_b2b_toggle_seq s;
            s = cu_tc601_b2b_toggle_seq::type_id::create("tc601");
            s.num_cycles = 100; s.start(env.agt.sqr);
        end
        begin
            cu_tc602_rtype_sweep_seq s;
            s = cu_tc602_rtype_sweep_seq::type_id::create("tc602");
            s.num_cycles = 500; s.start(env.agt.sqr);
        end
        begin
            cu_tc603_max_random_seq s;
            s = cu_tc603_max_random_seq::type_id::create("tc603");
            s.num_tx = 1000; s.start(env.agt.sqr);
        end
        phase.drop_objection(this);
    endtask
endclass : cu_stress_test


// ============================================================
// FULL REGRESSION TEST — runs cu_regression_seq (all TCs)
// ============================================================
class cu_regression_test extends cu_base_test;
    `uvm_component_utils(cu_regression_test)
    function new(string name="cu_regression_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        cu_regression_seq seq;
        seq = cu_regression_seq::type_id::create("regr_seq");
        phase.raise_objection(this);
        seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass : cu_regression_test

`endif // CU_TEST_SV
