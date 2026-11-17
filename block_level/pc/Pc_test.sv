`ifndef PC_TEST_SV
`define PC_TEST_SV

// Base test: builds env, handles agent config
class Pc_base_test extends uvm_test;

    `uvm_component_utils(Pc_base_test)

    Pc_env env;
    virtual Pc_if vif;

    function new(string name = "Pc_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = Pc_env::type_id::create("env", this);

        if (!uvm_config_db#(virtual Pc_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set for test")

        uvm_config_db#(virtual Pc_if.DRIVER)::set(this, "env.agent.driver", "vif", vif);
        uvm_config_db#(virtual Pc_if.MONITOR)::set(this, "env.agent.monitor", "vif", vif);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction

    task run_phase(uvm_phase phase);
        Pc_reset_seq reset_seq;
        phase.raise_objection(this);
        reset_seq = Pc_reset_seq::type_id::create("reset_seq");
        reset_seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

// Test 1: all_src - drive every legal pc_src value once
class Pc_all_src_test extends Pc_base_test;
    `uvm_component_utils(Pc_all_src_test)
    function new(string name = "Pc_all_src_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        Pc_reset_seq   reset_seq;
        Pc_all_src_seq src_seq;
        phase.raise_objection(this);
        reset_seq = Pc_reset_seq::type_id::create("reset_seq");
        reset_seq.start(env.agent.sequencer);
        src_seq = Pc_all_src_seq::type_id::create("src_seq");
        src_seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask
endclass

// Test 2: freeze - pc_freeze held, pc_current must not change
class Pc_freeze_test extends Pc_base_test;
    `uvm_component_utils(Pc_freeze_test)
    function new(string name = "Pc_freeze_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        Pc_reset_seq   reset_seq;
        Pc_all_src_seq src_seq;
        Pc_freeze_seq  freeze_seq;
        phase.raise_objection(this);
        reset_seq = Pc_reset_seq::type_id::create("reset_seq");
        reset_seq.start(env.agent.sequencer);
        src_seq = Pc_all_src_seq::type_id::create("src_seq");
        src_seq.start(env.agent.sequencer);
        freeze_seq = Pc_freeze_seq::type_id::create("freeze_seq");
        freeze_seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask
endclass

// Test 3: buffer_full - prefetch buffer full holds pc_current
class Pc_buffer_full_test extends Pc_base_test;
    `uvm_component_utils(Pc_buffer_full_test)
    function new(string name = "Pc_buffer_full_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        Pc_reset_seq         reset_seq;
        Pc_all_src_seq       src_seq;
        Pc_buffer_full_seq   bf_seq;
        phase.raise_objection(this);
        reset_seq = Pc_reset_seq::type_id::create("reset_seq");
        reset_seq.start(env.agent.sequencer);
        src_seq = Pc_all_src_seq::type_id::create("src_seq");
        src_seq.start(env.agent.sequencer);
        bf_seq = Pc_buffer_full_seq::type_id::create("bf_seq");
        bf_seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask
endclass

// Test 4: illegal_src - default arm of the case statement (pc_src = 5,6,7)
class Pc_illegal_src_test extends Pc_base_test;
    `uvm_component_utils(Pc_illegal_src_test)
    function new(string name = "Pc_illegal_src_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        Pc_reset_seq        reset_seq;
        Pc_illegal_src_seq  illegal_seq;
        phase.raise_objection(this);
        reset_seq = Pc_reset_seq::type_id::create("reset_seq");
        reset_seq.start(env.agent.sequencer);
        illegal_seq = Pc_illegal_src_seq::type_id::create("illegal_seq");
        illegal_seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask
endclass

// Test 5: random - closes remaining coverage via constrained-random stimulus
class Pc_random_test extends Pc_base_test;
    `uvm_component_utils(Pc_random_test)
    function new(string name = "Pc_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        Pc_reset_seq   reset_seq;
        Pc_random_seq rand_seq;
        phase.raise_objection(this);
        reset_seq = Pc_reset_seq::type_id::create("reset_seq");
        reset_seq.start(env.agent.sequencer);
        rand_seq = Pc_random_seq::type_id::create("rand_seq");
        assert(rand_seq.randomize());
        rand_seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask
endclass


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

`endif
