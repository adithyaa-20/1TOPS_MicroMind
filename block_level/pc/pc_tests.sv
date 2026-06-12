`ifndef PC_TESTS_SV
`define PC_TESTS_SV

// ============================================================
// FILE    : pc_tests.sv
// PURPOSE : All PC test classes
//
// CHANGES vs original:
//   - TC15 enum label renamed to TC15_RST_WITH_VARIOUS_SRC
//   - TC32_COVERAGE_CLOSURE added everywhere it must appear:
//       enum (in pc_sequences.sv), handle declaration,
//       build_phase, tc_list array (size 32), run list,
//       case dispatch
// ============================================================

// ── BASE TEST ─────────────────────────────────────────────────
class pc_base_test extends riscv_base_test #(pc_env);

    `uvm_component_utils(pc_base_test)

    function new(string name="pc_base_test", uvm_component parent=null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        `uvm_fatal("PC_BASE_TEST","Use a functional test, not pc_base_test directly")
    endtask

endclass

// ============================================================
// pc_all_tests_test — Runs ALL 32 test cases using enum
// This is the MASTER test called in regression
// ============================================================
class pc_all_tests_test extends pc_base_test;

    `uvm_component_utils(pc_all_tests_test)

    function new(string name="pc_all_tests_test", uvm_component parent=null);
        super.new(name, parent);
    endfunction

    // ── Sequence handles (one per TC) ────────────────────────
    pc_tc01_seq tc01; pc_tc02_seq tc02; pc_tc03_seq tc03;
    pc_tc04_seq tc04; pc_tc05_seq tc05; pc_tc06_seq tc06;
    pc_tc07_seq tc07; pc_tc08_seq tc08; pc_tc09_seq tc09;
    pc_tc10_seq tc10; pc_tc11_seq tc11; pc_tc12_seq tc12;
    pc_tc13_seq tc13; pc_tc14_seq tc14; pc_tc15_seq tc15;
    pc_tc16_seq tc16; pc_tc17_seq tc17; pc_tc18_seq tc18;
    pc_tc19_seq tc19; pc_tc20_seq tc20; pc_tc21_seq tc21;
    pc_tc22_seq tc22; pc_tc23_seq tc23; pc_tc24_seq tc24;
    pc_tc25_seq tc25; pc_tc26_seq tc26; pc_tc27_seq tc27;
    pc_tc28_seq tc28; pc_tc29_seq tc29; pc_tc30_seq tc30;
    pc_tc31_seq tc31;
    pc_tc32_seq tc32; // NEW — coverage closure

    // ── Create all sequence instances ────────────────────────
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        tc01 = pc_tc01_seq::type_id::create("tc01");
        tc02 = pc_tc02_seq::type_id::create("tc02");
        tc03 = pc_tc03_seq::type_id::create("tc03");
        tc04 = pc_tc04_seq::type_id::create("tc04");
        tc05 = pc_tc05_seq::type_id::create("tc05");
        tc06 = pc_tc06_seq::type_id::create("tc06");
        tc07 = pc_tc07_seq::type_id::create("tc07");
        tc08 = pc_tc08_seq::type_id::create("tc08");
        tc09 = pc_tc09_seq::type_id::create("tc09");
        tc10 = pc_tc10_seq::type_id::create("tc10");
        tc11 = pc_tc11_seq::type_id::create("tc11");
        tc12 = pc_tc12_seq::type_id::create("tc12");
        tc13 = pc_tc13_seq::type_id::create("tc13");
        tc14 = pc_tc14_seq::type_id::create("tc14");
        tc15 = pc_tc15_seq::type_id::create("tc15");
        tc16 = pc_tc16_seq::type_id::create("tc16");
        tc17 = pc_tc17_seq::type_id::create("tc17");
        tc18 = pc_tc18_seq::type_id::create("tc18");
        tc19 = pc_tc19_seq::type_id::create("tc19");
        tc20 = pc_tc20_seq::type_id::create("tc20");
        tc21 = pc_tc21_seq::type_id::create("tc21");
        tc22 = pc_tc22_seq::type_id::create("tc22");
        tc23 = pc_tc23_seq::type_id::create("tc23");
        tc24 = pc_tc24_seq::type_id::create("tc24");
        tc25 = pc_tc25_seq::type_id::create("tc25");
        tc26 = pc_tc26_seq::type_id::create("tc26");
        tc27 = pc_tc27_seq::type_id::create("tc27");
        tc28 = pc_tc28_seq::type_id::create("tc28");
        tc29 = pc_tc29_seq::type_id::create("tc29");
        tc30 = pc_tc30_seq::type_id::create("tc30");
        tc31 = pc_tc31_seq::type_id::create("tc31");
        tc32 = pc_tc32_seq::type_id::create("tc32"); // NEW
    endfunction

    // ── RUN PHASE: iterate through ALL TCs using enum ────────
    task run_phase(uvm_phase phase);
        pc_test_case_e tc_list[];
        phase.raise_objection(this, "Running all PC test cases");

        // Build ordered list — TC32 runs LAST so all directed
        // coverage-closure stimulus comes after the main suite
        tc_list = new[32];
        tc_list = '{
            TC01_POWER_ON_RESET,
            TC02_SEQUENTIAL_INCREMENT,
            TC03_BRANCH_TAKEN,
            TC04_JALR_JUMP,
            TC05_MRET_RETURN,
            TC06_TRAP_ENTRY,
            TC07_PC_FREEZE_HOLD,
            TC08_BUFFER_FULL_HOLD,
            TC09_FREEZE_THEN_RESUME,
            TC10_RESET_DURING_RUN,
            TC11_PC_NEXT_ADDER_SANITY,
            TC12_UNCONSTRAINED_RANDOM,
            TC13_RANDOM_FREEZE_PATTERN,
            TC14_WEIGHTED_PC_SRC,
            TC15_RST_WITH_VARIOUS_SRC,   // renamed + new body
            TC16_BURST_OF_JUMPS,
            TC17_ALTERNATING_FREEZE,
            TC18_MAX_PC_WRAP,
            TC19_TARGET_ZERO,
            TC20_TARGET_MAX,
            TC21_BOTH_FREEZE_INPUTS,
            TC22_RST_PLUS_FREEZE,
            TC23_RST_DURING_BRANCH,
            TC24_ONE_CYCLE_FREEZE,
            TC25_UNDEF_PC_SRC_101,
            TC26_UNDEF_PC_SRC_110,
            TC27_UNDEF_PC_SRC_111,
            TC28_UNALIGNED_TARGET,
            TC29_MAX_RUN,
            TC30_RAPID_FREEZE_TOGGLE,
            TC31_RESET_STORM,
            TC32_COVERAGE_CLOSURE       // NEW — runs last
        };

        foreach (tc_list[i]) begin
            run_tc(tc_list[i]);
        end

        phase.drop_objection(this, "All PC test cases done");
    endtask

    // ── Dispatch function — maps enum to sequence ─────────────
    task run_tc(pc_test_case_e tc);
        `uvm_info("PC_ALL_TESTS",
            $sformatf("=== Starting %s ===", tc.name()), UVM_LOW)

        case(tc)
            TC01_POWER_ON_RESET        : tc01.start(env.agt.sqr);
            TC02_SEQUENTIAL_INCREMENT  : tc02.start(env.agt.sqr);
            TC03_BRANCH_TAKEN          : tc03.start(env.agt.sqr);
            TC04_JALR_JUMP             : tc04.start(env.agt.sqr);
            TC05_MRET_RETURN           : tc05.start(env.agt.sqr);
            TC06_TRAP_ENTRY            : tc06.start(env.agt.sqr);
            TC07_PC_FREEZE_HOLD        : tc07.start(env.agt.sqr);
            TC08_BUFFER_FULL_HOLD      : tc08.start(env.agt.sqr);
            TC09_FREEZE_THEN_RESUME    : tc09.start(env.agt.sqr);
            TC10_RESET_DURING_RUN      : tc10.start(env.agt.sqr);
            TC11_PC_NEXT_ADDER_SANITY  : tc11.start(env.agt.sqr);
            TC12_UNCONSTRAINED_RANDOM  : tc12.start(env.agt.sqr);
            TC13_RANDOM_FREEZE_PATTERN : tc13.start(env.agt.sqr);
            TC14_WEIGHTED_PC_SRC       : tc14.start(env.agt.sqr);
            TC15_RST_WITH_VARIOUS_SRC  : tc15.start(env.agt.sqr);
            TC16_BURST_OF_JUMPS        : tc16.start(env.agt.sqr);
            TC17_ALTERNATING_FREEZE    : tc17.start(env.agt.sqr);
            TC18_MAX_PC_WRAP           : tc18.start(env.agt.sqr);
            TC19_TARGET_ZERO           : tc19.start(env.agt.sqr);
            TC20_TARGET_MAX            : tc20.start(env.agt.sqr);
            TC21_BOTH_FREEZE_INPUTS    : tc21.start(env.agt.sqr);
            TC22_RST_PLUS_FREEZE       : tc22.start(env.agt.sqr);
            TC23_RST_DURING_BRANCH     : tc23.start(env.agt.sqr);
            TC24_ONE_CYCLE_FREEZE      : tc24.start(env.agt.sqr);
            TC25_UNDEF_PC_SRC_101      : tc25.start(env.agt.sqr);
            TC26_UNDEF_PC_SRC_110      : tc26.start(env.agt.sqr);
            TC27_UNDEF_PC_SRC_111      : tc27.start(env.agt.sqr);
            TC28_UNALIGNED_TARGET      : tc28.start(env.agt.sqr);
            TC29_MAX_RUN               : tc29.start(env.agt.sqr);
            TC30_RAPID_FREEZE_TOGGLE   : tc30.start(env.agt.sqr);
            TC31_RESET_STORM           : tc31.start(env.agt.sqr);
            TC32_COVERAGE_CLOSURE      : tc32.start(env.agt.sqr);  // NEW
            default: `uvm_error("PC_ALL_TESTS","Unknown test case enum value")
        endcase

        `uvm_info("PC_ALL_TESTS",
            $sformatf("=== Completed %s ===", tc.name()), UVM_LOW)
    endtask

endclass

// ============================================================
// INDIVIDUAL TARGETED TESTS
// ============================================================

class pc_sanity_test extends pc_base_test;
    `uvm_component_utils(pc_sanity_test)
    function new(string name="pc_sanity_test",uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        pc_tc01_seq seq = pc_tc01_seq::type_id::create("seq");
        phase.raise_objection(this);
        seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass

class pc_directed_test extends pc_base_test;
    `uvm_component_utils(pc_directed_test)
    function new(string name="pc_directed_test",uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this,"Directed tests TC02-TC11");
        begin pc_tc02_seq s=pc_tc02_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc03_seq s=pc_tc03_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc04_seq s=pc_tc04_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc05_seq s=pc_tc05_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc06_seq s=pc_tc06_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc07_seq s=pc_tc07_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc08_seq s=pc_tc08_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc09_seq s=pc_tc09_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc10_seq s=pc_tc10_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc11_seq s=pc_tc11_seq::type_id::create("s"); s.start(env.agt.sqr); end
        phase.drop_objection(this);
    endtask
endclass

class pc_random_test extends pc_base_test;
    `uvm_component_utils(pc_random_test)
    function new(string name="pc_random_test",uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this,"Random tests TC12-TC13");
        begin pc_tc12_seq s=pc_tc12_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc13_seq s=pc_tc13_seq::type_id::create("s"); s.start(env.agt.sqr); end
        phase.drop_objection(this);
    endtask
endclass

class pc_corner_test extends pc_base_test;
    `uvm_component_utils(pc_corner_test)
    function new(string name="pc_corner_test",uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this,"Corner tests TC18-TC24");
        begin pc_tc18_seq s=pc_tc18_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc19_seq s=pc_tc19_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc20_seq s=pc_tc20_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc21_seq s=pc_tc21_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc22_seq s=pc_tc22_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc23_seq s=pc_tc23_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc24_seq s=pc_tc24_seq::type_id::create("s"); s.start(env.agt.sqr); end
        phase.drop_objection(this);
    endtask
endclass

class pc_stress_test extends pc_base_test;
    `uvm_component_utils(pc_stress_test)
    function new(string name="pc_stress_test",uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this,"Stress tests TC29-TC31");
        begin pc_tc29_seq s=pc_tc29_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc30_seq s=pc_tc30_seq::type_id::create("s"); s.start(env.agt.sqr); end
        begin pc_tc31_seq s=pc_tc31_seq::type_id::create("s"); s.start(env.agt.sqr); end
        phase.drop_objection(this);
    endtask
endclass

// ── Targeted test to run ONLY TC32 for fast coverage debug ───
class pc_coverage_closure_test extends pc_base_test;
    `uvm_component_utils(pc_coverage_closure_test)
    function new(string name="pc_coverage_closure_test",uvm_component parent=null);
        super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
        pc_tc32_seq s = pc_tc32_seq::type_id::create("s");
        phase.raise_objection(this,"TC32 coverage closure");
        s.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass

`endif
