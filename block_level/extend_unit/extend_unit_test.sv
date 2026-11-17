`ifndef EXTEND_UNIT_TEST_SV
`define EXTEND_UNIT_TEST_SV

// ============================================================
// FILE    : extend_unit_test.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : All UVM tests for the extend_unit block
//
//   Tests:
//     extend_unit_rand_test     — TC-R01  : 2000 random txns
//     extend_unit_directed_test — TC-D01 to TC-D10, TC-CC01 to TC-CC07
//     extend_unit_type_test     — TC-R02  : 500 txns x 7 types
//     extend_unit_weighted_test — TC-CR01 : weighted imm_src dist
//     extend_unit_signbit_test  — TC-CR02 : alternating sign bit
//     extend_unit_switch_test   — TC-CR03 : back-to-back switch
//     extend_unit_undef_test    — TC-E01  : undefined imm_src=111
//     extend_unit_rapid_test    — TC-ST01 : rapid switch 5000 cycles
//     extend_unit_longrun_test  — TC-ST02 : single encoding 10000
//     extend_unit_altsign_test  — TC-ST03 : alternating sign 2000
//     extend_unit_full_test     — all tests combined
// ============================================================

`include "riscv_pkg.sv"
import riscv_pkg::*;

// ============================================================
// TC-R01: RANDOM TEST — 2000 fully random transactions
// ============================================================
class extend_unit_rand_test extends riscv_base_test #(extend_unit_env);

    `uvm_component_utils(extend_unit_rand_test)

    function new(string name = "extend_unit_rand_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        extend_unit_rand_seq seq;
        seq = extend_unit_rand_seq::type_id::create("seq");
        seq.num_txns = 2000;
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask

endclass : extend_unit_rand_test


// ============================================================
// TC-D01 to TC-D10, TC-CC01 to TC-CC07: DIRECTED TEST
// ============================================================
class extend_unit_directed_test extends riscv_base_test #(extend_unit_env);

    `uvm_component_utils(extend_unit_directed_test)

    function new(string name = "extend_unit_directed_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        extend_unit_directed_seq seq;
        seq = extend_unit_directed_seq::type_id::create("seq");
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask

endclass : extend_unit_directed_test


// ============================================================
// TC-R02: TYPE TEST — 500 txns x 7 types = 3500 total
// ============================================================
class extend_unit_type_test extends riscv_base_test #(extend_unit_env);

    `uvm_component_utils(extend_unit_type_test)

    function new(string name = "extend_unit_type_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        extend_unit_type_seq seq;
        seq = extend_unit_type_seq::type_id::create("seq");
        seq.txns_per_type = 500;
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask

endclass : extend_unit_type_test


// ============================================================
// TC-CR01: WEIGHTED TEST — 1000 txns with weighted imm_src
// ============================================================
class extend_unit_weighted_test extends riscv_base_test #(extend_unit_env);

    `uvm_component_utils(extend_unit_weighted_test)

    function new(string name = "extend_unit_weighted_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        extend_unit_weighted_seq seq;
        seq = extend_unit_weighted_seq::type_id::create("seq");
        seq.num_txns = 1000;
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask

endclass : extend_unit_weighted_test


// ============================================================
// TC-CR02: SIGN BIT STRESS — 500 txns alternating imm[31]
// ============================================================
class extend_unit_signbit_test extends riscv_base_test #(extend_unit_env);

    `uvm_component_utils(extend_unit_signbit_test)

    function new(string name = "extend_unit_signbit_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        extend_unit_signbit_seq seq;
        seq = extend_unit_signbit_seq::type_id::create("seq");
        seq.num_txns = 500;
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask

endclass : extend_unit_signbit_test


// ============================================================
// TC-CR03: SWITCH TEST — 700 txns back-to-back encoding switch
// ============================================================
class extend_unit_switch_test extends riscv_base_test #(extend_unit_env);

    `uvm_component_utils(extend_unit_switch_test)

    function new(string name = "extend_unit_switch_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        extend_unit_switch_seq seq;
        seq = extend_unit_switch_seq::type_id::create("seq");
        seq.num_txns = 700;
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask

endclass : extend_unit_switch_test


// ============================================================
// TC-E01: UNDEFINED TEST — 100 txns with imm_src=111
// ============================================================
class extend_unit_undef_test extends riscv_base_test #(extend_unit_env);

    `uvm_component_utils(extend_unit_undef_test)

    function new(string name = "extend_unit_undef_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        extend_unit_undef_seq seq;
        seq = extend_unit_undef_seq::type_id::create("seq");
        seq.num_txns = 100;
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask

endclass : extend_unit_undef_test


// ============================================================
// TC-ST01: RAPID TEST — 5000 cycles rapid encoding switch
// ============================================================
class extend_unit_rapid_test extends riscv_base_test #(extend_unit_env);

    `uvm_component_utils(extend_unit_rapid_test)

    function new(string name = "extend_unit_rapid_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        extend_unit_rapid_seq seq;
        seq = extend_unit_rapid_seq::type_id::create("seq");
        seq.num_txns = 5000;
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask

endclass : extend_unit_rapid_test


// ============================================================
// TC-ST02: LONG RUN TEST — 10000 txns single encoding
// ============================================================
class extend_unit_longrun_test extends riscv_base_test #(extend_unit_env);

    `uvm_component_utils(extend_unit_longrun_test)

    function new(string name = "extend_unit_longrun_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        extend_unit_longrun_seq seq;
        seq = extend_unit_longrun_seq::type_id::create("seq");
        seq.num_txns = 10000;
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask

endclass : extend_unit_longrun_test


// ============================================================
// TC-ST03: ALTERNATING SIGN TEST — 2000 txns sign toggling
// ============================================================
class extend_unit_altsign_test extends riscv_base_test #(extend_unit_env);

    `uvm_component_utils(extend_unit_altsign_test)

    function new(string name = "extend_unit_altsign_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        extend_unit_altsign_seq seq;
        seq = extend_unit_altsign_seq::type_id::create("seq");
        seq.num_txns = 2000;
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask

endclass : extend_unit_altsign_test


// ============================================================
// FULL REGRESSION TEST — runs all tests in sequence
//   Phase 1 : Directed corner cases
//   Phase 2 : Per-type exhaustive sweep
//   Phase 3 : Weighted distribution
//   Phase 4 : Sign bit stress
//   Phase 5 : Back-to-back switch
//   Phase 6 : Rapid encoding switch
//   Phase 7 : Long run single encoding
//   Phase 8 : Alternating sign stress
//   Phase 9 : Full random
// ============================================================
class extend_unit_full_test extends riscv_base_test #(extend_unit_env);

    `uvm_component_utils(extend_unit_full_test)

    function new(string name = "extend_unit_full_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        extend_unit_directed_seq  d_seq;
        extend_unit_type_seq      t_seq;
        extend_unit_weighted_seq  w_seq;
        extend_unit_signbit_seq   s_seq;
        extend_unit_switch_seq    sw_seq;
        extend_unit_rapid_seq     r_seq;
        extend_unit_longrun_seq   l_seq;
        extend_unit_altsign_seq   a_seq;
	extend_unit_extreme_cross_seq ext_seq;
        extend_unit_rand_seq      rnd_seq;
	extend_unit_undef_seq     u_seq;
	

        phase.raise_objection(this);

            `uvm_info("EXT_FULL_TEST", "=== Phase 1: Directed corner cases ===", UVM_LOW)
            d_seq = extend_unit_directed_seq::type_id::create("d_seq");
            d_seq.start(env.agt.sqr);

            `uvm_info("EXT_FULL_TEST", "=== Phase 2: Per-type sweep (3500 txns) ===", UVM_LOW)
            t_seq = extend_unit_type_seq::type_id::create("t_seq");
            t_seq.txns_per_type = 500;
            t_seq.start(env.agt.sqr);

            `uvm_info("EXT_FULL_TEST", "=== Phase 3: Weighted distribution (1000 txns) ===", UVM_LOW)
            w_seq = extend_unit_weighted_seq::type_id::create("w_seq");
            w_seq.num_txns = 1000;
            w_seq.start(env.agt.sqr);

            `uvm_info("EXT_FULL_TEST", "=== Phase 4: Sign bit stress (500 txns) ===", UVM_LOW)
            s_seq = extend_unit_signbit_seq::type_id::create("s_seq");
            s_seq.num_txns = 500;
            s_seq.start(env.agt.sqr);

            `uvm_info("EXT_FULL_TEST", "=== Phase 5: Back-to-back switch (700 txns) ===", UVM_LOW)
            sw_seq = extend_unit_switch_seq::type_id::create("sw_seq");
            sw_seq.num_txns = 700;
            sw_seq.start(env.agt.sqr);

            `uvm_info("EXT_FULL_TEST", "=== Phase 6: Rapid encoding switch (5000 txns) ===", UVM_LOW)
            r_seq = extend_unit_rapid_seq::type_id::create("r_seq");
            r_seq.num_txns = 5000;
            r_seq.start(env.agt.sqr);

            `uvm_info("EXT_FULL_TEST", "=== Phase 7: Long run single encoding (10000 txns) ===", UVM_LOW)
            l_seq = extend_unit_longrun_seq::type_id::create("l_seq");
            l_seq.num_txns = 10000;
            l_seq.start(env.agt.sqr);

            `uvm_info("EXT_FULL_TEST", "=== Phase 8: Alternating sign stress (2000 txns) ===", UVM_LOW)
            a_seq = extend_unit_altsign_seq::type_id::create("a_seq");
            a_seq.num_txns = 2000;
            a_seq.start(env.agt.sqr);

            `uvm_info("EXT_FULL_TEST", "=== Phase 9: Full random (2000 txns) ===", UVM_LOW)
            rnd_seq = extend_unit_rand_seq::type_id::create("rnd_seq");
            rnd_seq.num_txns = 2000;
           rnd_seq.start(env.agt.sqr);


	    `uvm_info("EXT_FULL_TEST", "=== Phase 10: Extreme cross coverage (12 txns) ===", UVM_LOW)
            ext_seq = extend_unit_extreme_cross_seq::type_id::create("ext_seq");
            ext_seq.start(env.agt.sqr);

            `uvm_info("EXT_FULL_TEST", "=== Phase 11: Undefined imm_src (100 txns) ===", UVM_LOW)
            u_seq = extend_unit_undef_seq::type_id::create("u_seq");
            u_seq.num_txns = 100;
            u_seq.start(env.agt.sqr);

        phase.drop_objection(this);
    endtask
endclass : extend_unit_full_test



// ===================== ADDED TESTS =====================

`define EXT_ADDED_TEST(TNAME, SEQT) \
class TNAME extends riscv_base_test #(extend_unit_env); \
    `uvm_component_utils(TNAME) \
    function new(string name = `"TNAME`", uvm_component parent = null); \
        super.new(name, parent); \
    endfunction \
    task run_phase(uvm_phase phase); \
        SEQT s; \
        s = SEQT::type_id::create("s"); \
        phase.raise_objection(this); \
            s.start(env.agt.sqr); \
        phase.drop_objection(this); \
    endtask \
endclass

`EXT_ADDED_TEST(extend_unit_walk1_test,     extend_unit_walk1_seq)
`EXT_ADDED_TEST(extend_unit_walk0_test,     extend_unit_walk0_seq)
`EXT_ADDED_TEST(extend_unit_dontcare_test,  extend_unit_dontcare_seq)
`EXT_ADDED_TEST(extend_unit_srcsweep_test,  extend_unit_srcsweep_seq)
`EXT_ADDED_TEST(extend_unit_srcpair_test,   extend_unit_srcpair_seq)
`EXT_ADDED_TEST(extend_unit_boundary_test,  extend_unit_boundary_seq)
`EXT_ADDED_TEST(extend_unit_undefzero_test, extend_unit_undefzero_seq)
`EXT_ADDED_TEST(extend_unit_randundef_test, extend_unit_randundef_seq)
`undef EXT_ADDED_TEST

// all added tests in one run
class extend_unit_added_full_test extends riscv_base_test #(extend_unit_env);
    `uvm_component_utils(extend_unit_added_full_test)
    function new(string name = "extend_unit_added_full_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        extend_unit_walk1_seq     s1;
        extend_unit_walk0_seq     s2;
        extend_unit_dontcare_seq  s3;
        extend_unit_srcsweep_seq  s4;
        extend_unit_srcpair_seq   s5;
        extend_unit_boundary_seq  s6;
        extend_unit_undefzero_seq s7;
        extend_unit_randundef_seq s8;
        phase.raise_objection(this);
            s1 = extend_unit_walk1_seq::type_id::create("s1");     s1.start(env.agt.sqr);
            s2 = extend_unit_walk0_seq::type_id::create("s2");     s2.start(env.agt.sqr);
            s3 = extend_unit_dontcare_seq::type_id::create("s3");  s3.start(env.agt.sqr);
            s4 = extend_unit_srcsweep_seq::type_id::create("s4");  s4.start(env.agt.sqr);
            s5 = extend_unit_srcpair_seq::type_id::create("s5");   s5.start(env.agt.sqr);
            s6 = extend_unit_boundary_seq::type_id::create("s6");  s6.start(env.agt.sqr);
            s7 = extend_unit_undefzero_seq::type_id::create("s7"); s7.start(env.agt.sqr);
            s8 = extend_unit_randundef_seq::type_id::create("s8"); s8.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
endclass

`endif // EXTEND_UNIT_TEST_SV
