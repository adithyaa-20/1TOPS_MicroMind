`ifndef CU_TEST_SV
`define CU_TEST_SV

// ============================================================
// FILE    : ControlUnit_test.sv
// PURPOSE : 24 UVM tests for the Control Unit
//
//   #  Test                        Sequences
//   1  cu_sanity_test              TC-001
//   2  cu_directed_test            TC-101..TC-121
//   3  cu_random_test              TC-201..202
//   4  cu_constrained_test         TC-301..305
//   5  cu_corner_test              TC-401..406
//   6  cu_error_test               TC-501..504
//   7  cu_stress_test              TC-601..603
//   8  cu_regression_test          everything (ext regression, excl. P206)
//   9  cu_system_csr_reg_test      TC-701
//  10  cu_system_csr_imm_test      TC-702
//  11  cu_system_priv_test         TC-703
//  12  cu_system_sweep_test        TC-704
//  13  cu_decode_shadow_test       TC-705
//  14  cu_bitflip_test             TC-706
//  15  cu_rtype_exhaustive_test    TC-707
//  16  cu_itype_exhaustive_test    TC-708
//  17  cu_opc_fn3_exhaustive_test  TC-709
//  18  cu_no_history_test         TC-710
//  19  cu_weighted_all_test        TC-711
//  20  cu_closure_test             TC-998/999/1000/final
//  21  cu_plan_exhaustive_test     P203, P205, P206 (131,072 vectors)
//  22  cu_plan_transition_test     P502..P509
//  23  cu_plan_boundary_test       P115, P308
//  24  cu_plan_xprop_test          X inputs (P309) + rapid changes (P510)
//
//  ISA-MAX: EVERY test above automatically finishes with
//  cu_isa_max_seq (base RV32I + M-ext + CSR at max volume,
//  ~17.7k transactions). It is hooked in cu_base_test via
//  phase_ready_to_end, so no per-test edits are needed.
//    +NO_ISA_MAX        skip the extra pass (debug)
//    +ISA_MIX=<n>       override the random-interleave count
// ============================================================

class cu_base_test extends uvm_test;

    `uvm_component_utils(cu_base_test)

    cu_env env;
    virtual cu_if vif;                      // used by tests that drive the vif
    bit isa_max_done;                       // ISA-MAX runs once per test

    function new(string name = "cu_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // was 10_000_000; every test now carries ~17.7k extra transactions
        uvm_top.set_timeout(100_000_000);
        env = cu_env::type_id::create("env", this);
        if (!uvm_config_db #(virtual cu_if)::get(this, "", "cu_vif", vif))
            `uvm_fatal("CU_TEST", "cu_vif not found in config_db")
        // plan TC-606: log the seed so any failure can be replayed
        `uvm_info("SEED", $sformatf("Initial random seed = %0d",
                  $get_initial_random_seed()), UVM_LOW)
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        `uvm_info("CU_TEST", "UVM Component Topology:", UVM_LOW)
        uvm_top.print_topology();
    endfunction

    virtual task run_phase(uvm_phase phase);
        `uvm_fatal("CU_BASE_TEST", "run_phase() must be overridden in a concrete test")
    endtask

    // Shared helper
    task run_seq(uvm_sequence_base seq);
        seq.start(env.agt.sqr);
    endtask

    // Shared helper: wait n clock edges
    task wait_clks(int n);
        repeat (n) @(posedge vif.clk);
    endtask

    // ── ISA-MAX: base + M-ext + CSR at max volume ───────────
    task run_isa_max();
        cu_isa_max_seq s;
        int unsigned   n;
        s = cu_isa_max_seq::type_id::create("isa_max");
        if ($value$plusargs("ISA_MIX=%d", n)) s.mix_tx = n;
        `uvm_info("ISA_MAX", "Starting base + M-ext + CSR max pass", UVM_LOW)
        run_seq(s);
    endtask

    // When a test's own objections drop, run ISA-MAX once, then end.
    virtual function void phase_ready_to_end(uvm_phase phase);
        if (phase.get_name() != "run") return;
        if (isa_max_done || $test$plusargs("NO_ISA_MAX")) return;
        isa_max_done = 1;
        phase.raise_objection(this, "ISA max pass");
        fork
            begin
                run_isa_max();
                wait_clks(4);
                phase.drop_objection(this, "ISA max pass");
            end
        join_none
    endfunction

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
                 \n╚══════════════════════════════╝", get_type_name()), UVM_LOW)
        else
            `uvm_info("CU_TEST", $sformatf(
                "\n╔══════════════════════════════╗\
                 \n║  TEST RESULT : FAILED        ║\
                 \n║  Errors : %-5d Fatals: %-5d ║\
                 \n╚══════════════════════════════╝", errs, fatals), UVM_LOW)
    endfunction

endclass : cu_base_test


// ── 1. SANITY ───────────────────────────────────────────────
class cu_sanity_test extends cu_base_test;
    `uvm_component_utils(cu_sanity_test)
    function new(string name="cu_sanity_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_sanity_seq::type_id::create("seq"));
        phase.drop_objection(this);
    endtask
endclass : cu_sanity_test


// ── 2. DIRECTED ─────────────────────────────────────────────
class cu_directed_test extends cu_base_test;
    `uvm_component_utils(cu_directed_test)
    function new(string name="cu_directed_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc101_rtype_add_seq::type_id::create("tc101"));
        run_seq(cu_tc102_rtype_sub_seq::type_id::create("tc102"));
        run_seq(cu_tc103_rtype_sll_seq::type_id::create("tc103"));
        run_seq(cu_tc104_rtype_srl_sra_seq::type_id::create("tc104"));
        run_seq(cu_tc105_mext_mul_seq::type_id::create("tc105"));
        run_seq(cu_tc106_mext_sweep_seq::type_id::create("tc106"));
        run_seq(cu_tc107_addi_seq::type_id::create("tc107"));
        run_seq(cu_tc108_srli_srai_seq::type_id::create("tc108"));
        run_seq(cu_tc109_itype_sweep_seq::type_id::create("tc109"));
        run_seq(cu_tc110_load_seq::type_id::create("tc110"));
        run_seq(cu_tc111_store_seq::type_id::create("tc111"));
        run_seq(cu_tc112_branch_seq::type_id::create("tc112"));
        run_seq(cu_tc113_branch_u_seq::type_id::create("tc113"));
        run_seq(cu_tc114_lui_seq::type_id::create("tc114"));
        run_seq(cu_tc115_auipc_seq::type_id::create("tc115"));
        run_seq(cu_tc116_jal_seq::type_id::create("tc116"));
        run_seq(cu_tc117_jalr_seq::type_id::create("tc117"));
        run_seq(cu_tc118_opcode_id_seq::type_id::create("tc118"));
        run_seq(cu_tc119_fn3_id_seq::type_id::create("tc119"));
        run_seq(cu_tc120_mem_mutex_seq::type_id::create("tc120"));
        run_seq(cu_tc121_fence_seq::type_id::create("tc121"));
        phase.drop_objection(this);
    endtask
endclass : cu_directed_test


// ── 3. RANDOM ───────────────────────────────────────────────
class cu_random_test extends cu_base_test;
    `uvm_component_utils(cu_random_test)
    function new(string name="cu_random_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        cu_tc201_full_random_seq  s201;
        cu_tc202_rtype_random_seq s202;
        phase.raise_objection(this);
        s201 = cu_tc201_full_random_seq::type_id::create("tc201");
        s201.num_tx = 5000;
        run_seq(s201);
        s202 = cu_tc202_rtype_random_seq::type_id::create("tc202");
        s202.num_tx = 2000;
        run_seq(s202);
        phase.drop_objection(this);
    endtask
endclass : cu_random_test


// ── 4. CONSTRAINED RANDOM ───────────────────────────────────
class cu_constrained_test extends cu_base_test;
    `uvm_component_utils(cu_constrained_test)
    function new(string name="cu_constrained_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        begin cu_tc301_weighted_seq s;  s = cu_tc301_weighted_seq::type_id::create("tc301");
              s.num_tx = 10000; run_seq(s); end
        begin cu_tc302_mext_focus_seq s; s = cu_tc302_mext_focus_seq::type_id::create("tc302");
              s.num_tx = 500; run_seq(s); end
        begin cu_tc303_ls_pair_seq s;   s = cu_tc303_ls_pair_seq::type_id::create("tc303");
              s.num_pairs = 500; run_seq(s); end
        begin cu_tc304_branch_cov_seq s; s = cu_tc304_branch_cov_seq::type_id::create("tc304");
              s.num_tx = 500; run_seq(s); end
        begin cu_tc305_jalr_fn3_nr0_seq s; s = cu_tc305_jalr_fn3_nr0_seq::type_id::create("tc305");
              s.num_tx = 200; run_seq(s); end
        phase.drop_objection(this);
    endtask
endclass : cu_constrained_test


// ── 5. CORNER ───────────────────────────────────────────────
class cu_corner_test extends cu_base_test;
    `uvm_component_utils(cu_corner_test)
    function new(string name="cu_corner_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc401_allzero_seq::type_id::create("tc401"));
        run_seq(cu_tc402_allones_seq::type_id::create("tc402"));
        run_seq(cu_tc403_opcode_sweep_seq::type_id::create("tc403"));
        run_seq(cu_tc404_remu_edge_seq::type_id::create("tc404"));
        run_seq(cu_tc405_jalr_boundary_seq::type_id::create("tc405"));
        run_seq(cu_tc406_store_use_rs2_seq::type_id::create("tc406"));
        phase.drop_objection(this);
    endtask
endclass : cu_corner_test


// ── 6. ERROR / ILLEGAL ──────────────────────────────────────
class cu_error_test extends cu_base_test;
    `uvm_component_utils(cu_error_test)
    function new(string name="cu_error_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        begin cu_tc501_illegal_opc_seq s; s = cu_tc501_illegal_opc_seq::type_id::create("tc501");
              s.num_tx = 100; run_seq(s); end
        begin cu_tc502_undef_fn3_seq s;   s = cu_tc502_undef_fn3_seq::type_id::create("tc502");
              s.num_tx = 50; run_seq(s); end
        run_seq(cu_tc503_jalr_bad_fn3_seq::type_id::create("tc503"));
        begin cu_tc504_itype_bad_fn7_seq s; s = cu_tc504_itype_bad_fn7_seq::type_id::create("tc504");
              s.num_tx = 50; run_seq(s); end
        phase.drop_objection(this);
    endtask
endclass : cu_error_test


// ── 7. STRESS ───────────────────────────────────────────────
class cu_stress_test extends cu_base_test;
    `uvm_component_utils(cu_stress_test)
    function new(string name="cu_stress_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        begin cu_tc601_b2b_toggle_seq s; s = cu_tc601_b2b_toggle_seq::type_id::create("tc601");
              s.num_cycles = 100; run_seq(s); end
        begin cu_tc602_rtype_sweep_seq s; s = cu_tc602_rtype_sweep_seq::type_id::create("tc602");
              s.num_cycles = 500; run_seq(s); end
        begin cu_tc603_max_random_seq s;  s = cu_tc603_max_random_seq::type_id::create("tc603");
              s.num_tx = 1000; run_seq(s); end
        phase.drop_objection(this);
    endtask
endclass : cu_stress_test


// ── 8. FULL REGRESSION (original + all new) ─────────────────
class cu_regression_test extends cu_base_test;
    `uvm_component_utils(cu_regression_test)
    function new(string name="cu_regression_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_regression_ext_seq::type_id::create("regr_seq"));
        phase.drop_objection(this);
    endtask
endclass : cu_regression_test


// ============================================================
// NEW TESTS 9..20
// ============================================================

// ── 9. SYSTEM: CSR register form ────────────────────────────
class cu_system_csr_reg_test extends cu_base_test;
    `uvm_component_utils(cu_system_csr_reg_test)
    function new(string name="cu_system_csr_reg_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc701_csr_reg_seq::type_id::create("tc701"));
        phase.drop_objection(this);
    endtask
endclass : cu_system_csr_reg_test

// ── 10. SYSTEM: CSR immediate form ──────────────────────────
class cu_system_csr_imm_test extends cu_base_test;
    `uvm_component_utils(cu_system_csr_imm_test)
    function new(string name="cu_system_csr_imm_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc702_csr_imm_seq::type_id::create("tc702"));
        phase.drop_objection(this);
    endtask
endclass : cu_system_csr_imm_test

// ── 11. SYSTEM: ECALL/EBREAK/MRET + reserved ────────────────
class cu_system_priv_test extends cu_base_test;
    `uvm_component_utils(cu_system_priv_test)
    function new(string name="cu_system_priv_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc703_sys_priv_seq::type_id::create("tc703"));
        phase.drop_objection(this);
    endtask
endclass : cu_system_priv_test

// ── 12. SYSTEM: fn_3 x fn_7 sweep ───────────────────────────
class cu_system_sweep_test extends cu_base_test;
    `uvm_component_utils(cu_system_sweep_test)
    function new(string name="cu_system_sweep_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc704_sys_sweep_seq::type_id::create("tc704"));
        phase.drop_objection(this);
    endtask
endclass : cu_system_sweep_test

// ── 13. JALR / SYSTEM shadowing regression ──────────────────
class cu_decode_shadow_test extends cu_base_test;
    `uvm_component_utils(cu_decode_shadow_test)
    function new(string name="cu_decode_shadow_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc705_decode_shadow_seq::type_id::create("tc705"));
        phase.drop_objection(this);
    endtask
endclass : cu_decode_shadow_test

// ── 14. Opcode single-bit-flip ──────────────────────────────
class cu_bitflip_test extends cu_base_test;
    `uvm_component_utils(cu_bitflip_test)
    function new(string name="cu_bitflip_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc706_bitflip_seq::type_id::create("tc706"));
        phase.drop_objection(this);
    endtask
endclass : cu_bitflip_test

// ── 15. R-type exhaustive ───────────────────────────────────
class cu_rtype_exhaustive_test extends cu_base_test;
    `uvm_component_utils(cu_rtype_exhaustive_test)
    function new(string name="cu_rtype_exhaustive_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc707_rtype_exhaustive_seq::type_id::create("tc707"));
        phase.drop_objection(this);
    endtask
endclass : cu_rtype_exhaustive_test

// ── 16. I-type exhaustive ───────────────────────────────────
class cu_itype_exhaustive_test extends cu_base_test;
    `uvm_component_utils(cu_itype_exhaustive_test)
    function new(string name="cu_itype_exhaustive_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc708_itype_exhaustive_seq::type_id::create("tc708"));
        phase.drop_objection(this);
    endtask
endclass : cu_itype_exhaustive_test

// ── 17. Opcode x fn_3 exhaustive ────────────────────────────
class cu_opc_fn3_exhaustive_test extends cu_base_test;
    `uvm_component_utils(cu_opc_fn3_exhaustive_test)
    function new(string name="cu_opc_fn3_exhaustive_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc709_opc_fn3_exhaustive_seq::type_id::create("tc709"));
        phase.drop_objection(this);
    endtask
endclass : cu_opc_fn3_exhaustive_test

// ── 18. History independence ────────────────────────────────
class cu_no_history_test extends cu_base_test;
    `uvm_component_utils(cu_no_history_test)
    function new(string name="cu_no_history_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc710_no_history_seq::type_id::create("tc710"));
        phase.drop_objection(this);
    endtask
endclass : cu_no_history_test

// ── 19. Weighted random over all 11 opcodes ─────────────────
class cu_weighted_all_test extends cu_base_test;
    `uvm_component_utils(cu_weighted_all_test)
    function new(string name="cu_weighted_all_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        cu_tc711_weighted_all_seq s;
        phase.raise_objection(this);
        s = cu_tc711_weighted_all_seq::type_id::create("tc711");
        s.num_tx = 5000;
        run_seq(s);
        phase.drop_objection(this);
    endtask
endclass : cu_weighted_all_test

// ── 20. Assertion / coverage / else-branch closure ──────────
class cu_closure_test extends cu_base_test;
    `uvm_component_utils(cu_closure_test)
    function new(string name="cu_closure_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_tc998_assert_closure_seq::type_id::create("tc998"));
        run_seq(cu_tc999_cov_closure_seq::type_id::create("tc999"));
        run_seq(cu_tc1000_else_closure_seq::type_id::create("tc1000"));
        run_seq(cu_tc_final_assert_seq::type_id::create("tc_final"));
        phase.drop_objection(this);
    endtask
endclass : cu_closure_test


// ============================================================
// VERIFICATION-PLAN TESTS 21..24
// ============================================================

// ── 21. EXHAUSTIVE (run with +MAX_CYCLES=2000000) ───────────
class cu_plan_exhaustive_test extends cu_base_test;
    `uvm_component_utils(cu_plan_exhaustive_test)
    function new(string name="cu_plan_exhaustive_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        uvm_top.set_timeout(1_000_000_000);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_p203_fn7_all_seq::type_id::create("p203"));
        run_seq(cu_p205_opc_fn7_seq::type_id::create("p205"));
        run_seq(cu_p206_exhaustive_seq::type_id::create("p206"));
        wait_clks(10);
        phase.drop_objection(this);
    endtask
endclass : cu_plan_exhaustive_test

// ── 22. TRANSITIONS ─────────────────────────────────────────
class cu_plan_transition_test extends cu_base_test;
    `uvm_component_utils(cu_plan_transition_test)
    function new(string name="cu_plan_transition_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_p502_valid_to_invalid_seq::type_id::create("p502"));
        run_seq(cu_p503_invalid_to_valid_seq::type_id::create("p503"));
        run_seq(cu_p504_only_opc_seq::type_id::create("p504"));
        run_seq(cu_p505_only_fn3_seq::type_id::create("p505"));
        run_seq(cu_p506_only_fn7_seq::type_id::create("p506"));
        run_seq(cu_p507_bitmut_seq::type_id::create("p507"));
        run_seq(cu_p508_repeat_seq::type_id::create("p508"));
        run_seq(cu_p509_alternate_seq::type_id::create("p509"));
        wait_clks(10);
        phase.drop_objection(this);
    endtask
endclass : cu_plan_transition_test

// ── 23. BOUNDARY / PRIVILEGED ───────────────────────────────
class cu_plan_boundary_test extends cu_base_test;
    `uvm_component_utils(cu_plan_boundary_test)
    function new(string name="cu_plan_boundary_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_seq(cu_p115_priv_enc_seq::type_id::create("p115"));
        run_seq(cu_p308_boundary_seq::type_id::create("p308"));
        wait_clks(10);
        phase.drop_objection(this);
    endtask
endclass : cu_plan_boundary_test

// ── 24. X INPUTS + RAPID CHANGES (drives vif directly) ──────
// X / glitches are applied only between the monitor's sample points
// and restored before the next edge, so the 2-state monitor and
// scoreboard never see X. Needs CLK_PERIOD >= 10 time units.
class cu_plan_xprop_test extends cu_base_test;
    `uvm_component_utils(cu_plan_xprop_test)

    bit [6:0]    opcs[11];
    int unsigned d;

    function new(string name="cu_plan_xprop_test", uvm_component parent=null);
        super.new(name,parent);
        d = `CLK_PERIOD / 10;
        if (d == 0) d = 1;
        opcs = '{`OPCODE_RTYPE, `OPCODE_ITYPE, `OPCODE_LTYPE, `OPCODE_STYPE,
                 `OPCODE_BTYPE, `OPCODE_JAL,   `OPCODE_JALR,  `OPCODE_LUI,
                 `OPCODE_AUIPC, `OPCODE_FENCE, `OPCODE_SYSTEM};
    endfunction

    // One X case. Checks:
    //  1. every output except fn_3_id is known (no X/Z)
    //  2. X op_code  -> every output equals its default value
    //  3. fn_3_id is X only when fn_3 itself is X (pure pass-through)
    task x_case(string nm, bit [6:0] opc, bit [2:0] f3, bit [6:0] f7,
                bit xo, bit xf3, bit xf7);
        logic [6:0] o; logic [2:0] f; logic [6:0] g;
        o = xo  ? 7'bx : opc;
        f = xf3 ? 3'bx : f3;
        g = xf7 ? 7'bx : f7;
        @(posedge vif.clk); #(d);
        vif.op_code = o; vif.fn_3 = f; vif.fn_7 = g;
        #(d);
        if ($isunknown({vif.op_code_id, vif.result_src, vif.mem_wr, vif.mem_r,
                        vif.alu_ctrl, vif.alu_src, vif.reg_wr, vif.use_rs1,
                        vif.use_rs2, vif.imm_src}))
            `uvm_error("P309", $sformatf(
                "[%s] X/Z on a control output (op=%b f3=%b f7=%b)", nm, o, f, g))
        if (xo && !( vif.op_code_id === `OPCODE_DEFAULT && vif.fn_3_id === `FUNCT3_0 &&
                     vif.result_src === `RESULT_ALU && vif.mem_wr === 1'b0 &&
                     vif.mem_r === 1'b0 && vif.alu_ctrl === `ALU_DEFAULT &&
                     vif.alu_src === 1'b0 && vif.reg_wr === 1'b0 &&
                     vif.use_rs1 === 1'b0 && vif.use_rs2 === 1'b0 &&
                     vif.imm_src === `IMM_ITYPE))
            `uvm_error("P309", $sformatf("[%s] X op_code did not give default outputs", nm))
        if (!xf3 && $isunknown(vif.fn_3_id))
            `uvm_error("P309", $sformatf("[%s] fn_3_id is X with a known fn_3", nm))
        vif.op_code = opc; vif.fn_3 = f3; vif.fn_7 = f7;     // restore known value
    endtask

    // P510: several input changes inside one clock; last value settles
    task rapid_bursts(int n);
        repeat (n) begin
            @(posedge vif.clk); #(d);
            repeat (4) begin
                vif.op_code = $urandom_range(0,1) ? opcs[$urandom_range(0,10)] : 7'($urandom);
                vif.fn_3    = 3'($urandom);
                vif.fn_7    = 7'($urandom);
                #(d);
            end
            // last value stays; monitor + scoreboard check it vs golden
        end
        wait_clks(4);
    endtask

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        wait_clks(5);
        for (int i = 0; i < 11; i++) begin
            x_case("fn3_X", opcs[i], 3'd0, `FUNCT7_NORMAL, 0, 1, 0);
            x_case("fn3_X", opcs[i], 3'd5, `FUNCT7_ALT,    0, 1, 0);
            for (int f3 = 0; f3 < 8; f3++)
                x_case("fn7_X", opcs[i], 3'(f3), `FUNCT7_NORMAL, 0, 0, 1);
        end
        for (int f3 = 0; f3 < 8; f3++) begin
            x_case("opc_X", `OPCODE_RTYPE, 3'(f3), `FUNCT7_NORMAL, 1, 0, 0);
            x_case("opc_X", `OPCODE_RTYPE, 3'(f3), `FUNCT7_MEXT,   1, 0, 0);
        end
        x_case("all_X", `OPCODE_RTYPE, 3'd0, `FUNCT7_NORMAL, 1, 1, 1);
        rapid_bursts(500);
        wait_clks(10);
        phase.drop_objection(this);
    endtask
endclass : cu_plan_xprop_test

`endif // CU_TEST_SV
