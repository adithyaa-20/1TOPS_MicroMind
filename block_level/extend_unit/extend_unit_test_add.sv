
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
