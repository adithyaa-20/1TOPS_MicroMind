`ifndef RESULTMUX_TEST_SV
`define RESULTMUX_TEST_SV

// ══════════════════════════════════════════════════════════════
//  Original combined test (unchanged): directed + 300 random + default
//  = 16 + 300 + 10 = 326 transactions
// ══════════════════════════════════════════════════════════════
class ResultMux_test extends uvm_test;
    `uvm_component_utils(ResultMux_test)

    ResultMux_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = ResultMux_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        ResultMux_directed_seq directed_seq;
        ResultMux_random_seq   random_seq;
        ResultMux_default_seq  default_seq;

        phase.raise_objection(this);

        // 1. Directed: hit every result_src bin with corner values first
        directed_seq = ResultMux_directed_seq::type_id::create("directed_seq");
        directed_seq.start(env.agent.sequencer);

        // 2. Random: bulk coverage
        random_seq = ResultMux_random_seq::type_id::create("random_seq");
        random_seq.num_transactions = 300;
        random_seq.start(env.agent.sequencer);

        // 3. Default-case: extra hits on 3'b111 bin
        default_seq = ResultMux_default_seq::type_id::create("default_seq");
        default_seq.start(env.agent.sequencer);

        phase.drop_objection(this);
    endtask
endclass


// ══════════════════════════════════════════════════════════════
//  NEW TESTS  (run with +UVM_TESTNAME=<test name>)
// ══════════════════════════════════════════════════════════════

// Base: builds env, raises/drops objection, derived tests fill run_sequences()
class ResultMux_base_test extends uvm_test;
    `uvm_component_utils(ResultMux_base_test)

    ResultMux_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = ResultMux_env::type_id::create("env", this);
    endfunction

    virtual task run_sequences();
    endtask

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_sequences();
        phase.drop_objection(this);
    endtask
endclass

// 1. Sanity — 8 transactions
class ResultMux_sanity_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_sanity_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_sanity_seq s = ResultMux_sanity_seq::type_id::create("s");
        s.start(env.agent.sequencer);
    endtask
endclass

// 2. Directed — 16 transactions
class ResultMux_directed_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_directed_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_directed_seq s = ResultMux_directed_seq::type_id::create("s");
        s.start(env.agent.sequencer);
    endtask
endclass

// 3. Corner — 32 transactions
class ResultMux_corner_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_corner_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_corner_seq s = ResultMux_corner_seq::type_id::create("s");
        s.start(env.agent.sequencer);
    endtask
endclass

// 4. Isolation — 32 transactions
class ResultMux_isolation_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_isolation_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_isolation_seq s = ResultMux_isolation_seq::type_id::create("s");
        s.start(env.agent.sequencer);
    endtask
endclass

// 5. Walking 1/0 — 512 transactions
class ResultMux_walking_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_walking_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_walking_seq s = ResultMux_walking_seq::type_id::create("s");
        s.start(env.agent.sequencer);
    endtask
endclass

// 6. Select transitions — 128 transactions
class ResultMux_transition_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_transition_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_transition_seq s = ResultMux_transition_seq::type_id::create("s");
        s.start(env.agent.sequencer);
    endtask
endclass

// 7. No history (A-B-A) — 168 transactions
class ResultMux_no_history_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_no_history_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_no_history_seq s = ResultMux_no_history_seq::type_id::create("s");
        s.start(env.agent.sequencer);
    endtask
endclass

// 8. Select bit-flip — 48 transactions
class ResultMux_bitflip_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_bitflip_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_bitflip_seq s = ResultMux_bitflip_seq::type_id::create("s");
        s.start(env.agent.sequencer);
    endtask
endclass

// 9. Hold (unselected inputs toggle) — 200 transactions
class ResultMux_hold_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_hold_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_hold_seq s = ResultMux_hold_seq::type_id::create("s");
        s.start(env.agent.sequencer);
    endtask
endclass

// 10. Default select 3'b111 — 10 + 80 = 90 transactions
class ResultMux_default_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_default_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_default_seq       d1 = ResultMux_default_seq::type_id::create("d1");
        ResultMux_default_sweep_seq d2 = ResultMux_default_sweep_seq::type_id::create("d2");
        d1.start(env.agent.sequencer);
        d2.start(env.agent.sequencer);
    endtask
endclass

// 11. X-propagation — 22 transactions
class ResultMux_xprop_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_xprop_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_xprop_seq s = ResultMux_xprop_seq::type_id::create("s");
        s.start(env.agent.sequencer);
    endtask
endclass

// 12. Random — 300 transactions
class ResultMux_random_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_random_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_random_seq s = ResultMux_random_seq::type_id::create("s");
        s.num_transactions = 300;
        s.start(env.agent.sequencer);
    endtask
endclass

// 13. Stress (weighted corners, select changes every cycle) — 1000 transactions
class ResultMux_stress_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_stress_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction
    virtual task run_sequences();
        ResultMux_stress_seq s = ResultMux_stress_seq::type_id::create("s");
        s.num_transactions = 1000;
        s.start(env.agent.sequencer);
    endtask
endclass

// 14. Full regression — every sequence once = 2,556 transactions
//     8+16+32+32+512+128+168+48+200+90+22+300+1000
class ResultMux_regression_test extends ResultMux_base_test;
    `uvm_component_utils(ResultMux_regression_test)
    function new(string name, uvm_component parent); super.new(name, parent); endfunction

    virtual task run_sequences();
        ResultMux_sanity_seq         s_sanity  = ResultMux_sanity_seq::type_id::create("s_sanity");
        ResultMux_directed_seq       s_direct  = ResultMux_directed_seq::type_id::create("s_direct");
        ResultMux_corner_seq         s_corner  = ResultMux_corner_seq::type_id::create("s_corner");
        ResultMux_isolation_seq      s_isol    = ResultMux_isolation_seq::type_id::create("s_isol");
        ResultMux_walking_seq        s_walk    = ResultMux_walking_seq::type_id::create("s_walk");
        ResultMux_transition_seq     s_trans   = ResultMux_transition_seq::type_id::create("s_trans");
        ResultMux_no_history_seq     s_nohist  = ResultMux_no_history_seq::type_id::create("s_nohist");
        ResultMux_bitflip_seq        s_flip    = ResultMux_bitflip_seq::type_id::create("s_flip");
        ResultMux_hold_seq           s_hold    = ResultMux_hold_seq::type_id::create("s_hold");
        ResultMux_default_seq        s_def     = ResultMux_default_seq::type_id::create("s_def");
        ResultMux_default_sweep_seq  s_defsw   = ResultMux_default_sweep_seq::type_id::create("s_defsw");
        ResultMux_xprop_seq          s_x       = ResultMux_xprop_seq::type_id::create("s_x");
        ResultMux_random_seq         s_rand    = ResultMux_random_seq::type_id::create("s_rand");
        ResultMux_stress_seq         s_stress  = ResultMux_stress_seq::type_id::create("s_stress");

        s_rand.num_transactions   = 300;
        s_stress.num_transactions = 1000;

        s_sanity.start(env.agent.sequencer);
        s_direct.start(env.agent.sequencer);
        s_corner.start(env.agent.sequencer);
        s_isol.start(env.agent.sequencer);
        s_walk.start(env.agent.sequencer);
        s_trans.start(env.agent.sequencer);
        s_nohist.start(env.agent.sequencer);
        s_flip.start(env.agent.sequencer);
        s_hold.start(env.agent.sequencer);
        s_def.start(env.agent.sequencer);
        s_defsw.start(env.agent.sequencer);
        s_x.start(env.agent.sequencer);
        s_rand.start(env.agent.sequencer);
        s_stress.start(env.agent.sequencer);
    endtask
endclass

`endif
