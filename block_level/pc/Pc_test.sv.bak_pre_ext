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

`endif
