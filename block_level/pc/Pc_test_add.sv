// ===================== ADDED TESTS =====================

`define PC_SEQ_TEST(TNAME, SNAME) \
class TNAME extends Pc_base_test; \
    `uvm_component_utils(TNAME) \
    function new(string name = `"TNAME`", uvm_component parent = null); \
        super.new(name, parent); \
    endfunction \
    task run_phase(uvm_phase phase); \
        Pc_reset_seq reset_seq; \
        SNAME s; \
        phase.raise_objection(this); \
        reset_seq = Pc_reset_seq::type_id::create("reset_seq"); \
        reset_seq.start(env.agent.sequencer); \
        s = SNAME::type_id::create("s"); \
        s.start(env.agent.sequencer); \
        phase.drop_objection(this); \
    endtask \
endclass

`PC_SEQ_TEST(Pc_freeze_all_src_test,       Pc_freeze_all_src_seq)
`PC_SEQ_TEST(Pc_buffer_full_all_src_test,  Pc_buffer_full_all_src_seq)
`PC_SEQ_TEST(Pc_freeze_and_full_test,      Pc_freeze_and_full_seq)
`PC_SEQ_TEST(Pc_src_pair_test,             Pc_src_pair_seq)
`PC_SEQ_TEST(Pc_reset_priority_test,       Pc_reset_priority_seq)
`PC_SEQ_TEST(Pc_wrap_test,                 Pc_wrap_seq)
`PC_SEQ_TEST(Pc_target_pattern_test,       Pc_target_pattern_seq)
`PC_SEQ_TEST(Pc_freeze_release_test,       Pc_freeze_release_seq)
`PC_SEQ_TEST(Pc_sequential_run_test,       Pc_sequential_run_seq)
`PC_SEQ_TEST(Pc_illegal_src_freeze_test,   Pc_illegal_src_freeze_seq)
`PC_SEQ_TEST(Pc_stress_test,               Pc_stress_seq)
`undef PC_SEQ_TEST

// 12. extended: all added sequences in order, one reset at the start
class Pc_extended_test extends Pc_base_test;
    `uvm_component_utils(Pc_extended_test)
    function new(string name = "Pc_extended_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        Pc_reset_seq                reset_seq;
        Pc_freeze_all_src_seq       s1;
        Pc_buffer_full_all_src_seq  s2;
        Pc_freeze_and_full_seq      s3;
        Pc_src_pair_seq             s4;
        Pc_reset_priority_seq       s5;
        Pc_wrap_seq                 s6;
        Pc_target_pattern_seq       s7;
        Pc_freeze_release_seq       s8;
        Pc_sequential_run_seq       s9;
        Pc_illegal_src_freeze_seq   s10;
        Pc_stress_seq               s11;
        phase.raise_objection(this);
        reset_seq = Pc_reset_seq::type_id::create("reset_seq");
        reset_seq.start(env.agent.sequencer);
        s1  = Pc_freeze_all_src_seq::type_id::create("s1");       s1.start(env.agent.sequencer);
        s2  = Pc_buffer_full_all_src_seq::type_id::create("s2");  s2.start(env.agent.sequencer);
        s3  = Pc_freeze_and_full_seq::type_id::create("s3");      s3.start(env.agent.sequencer);
        s4  = Pc_src_pair_seq::type_id::create("s4");             s4.start(env.agent.sequencer);
        s5  = Pc_reset_priority_seq::type_id::create("s5");       s5.start(env.agent.sequencer);
        s6  = Pc_wrap_seq::type_id::create("s6");                 s6.start(env.agent.sequencer);
        s7  = Pc_target_pattern_seq::type_id::create("s7");       s7.start(env.agent.sequencer);
        s8  = Pc_freeze_release_seq::type_id::create("s8");       s8.start(env.agent.sequencer);
        s9  = Pc_sequential_run_seq::type_id::create("s9");       s9.start(env.agent.sequencer);
        s10 = Pc_illegal_src_freeze_seq::type_id::create("s10");  s10.start(env.agent.sequencer);
        s11 = Pc_stress_seq::type_id::create("s11");              s11.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask
endclass
