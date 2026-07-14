`ifndef MULDIVUNIT_TEST_SV
`define MULDIVUNIT_TEST_SV

// ================================================================
// Base test
// KEY FIX: run_seq uses uvm_sequence_base (not parameterized type)
// ================================================================
class MulDivUnit_base_test extends uvm_test;
    `uvm_component_utils(MulDivUnit_base_test)
    MulDivUnit_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = MulDivUnit_env::type_id::create("env", this);
    endfunction

    // uvm_sequence_base avoids parameterized-type-in-task VCS restriction
    task run_seq(uvm_sequence_base seq);
        seq.start(env.agent.sequencer);
    endtask
endclass


// ================================================================
// TC01: Sanity
// ================================================================
class MulDivUnit_sanity_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_sanity_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_sanity_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_sanity_seq::type_id::create("seq");
        run_seq(seq);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// TC02-TC18: Directed
// ================================================================
class MulDivUnit_directed_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_directed_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_directed_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_directed_seq::type_id::create("seq");
        run_seq(seq);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// TC19-TC20: Reset mid-operation
// ================================================================
class MulDivUnit_reset_mid_op_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_reset_mid_op_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_reset_mid_op_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_reset_mid_op_seq::type_id::create("seq");
        run_seq(seq);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// TC21: Back-to-back blocking
// ================================================================
class MulDivUnit_backtoback_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_backtoback_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_backtoback_block_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_backtoback_block_seq::type_id::create("seq");
        run_seq(seq);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// TC22: Pure random
// ================================================================
class MulDivUnit_pure_rand_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_pure_rand_test)
    int unsigned n_txns = 200;
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'($value$plusargs("UVM_TESTCOUNT=%0d", n_txns));
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_pure_rand_seq seq;
        phase.raise_objection(this);
        seq        = MulDivUnit_pure_rand_seq::type_id::create("seq");
        seq.n_txns = n_txns;
        run_seq(seq);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// TC23: Constrained random
// ================================================================
class MulDivUnit_rand_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_rand_test)
    int unsigned n_txns = 400;
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        void'($value$plusargs("UVM_TESTCOUNT=%0d", n_txns));
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_rand_seq seq;
        phase.raise_objection(this);
        seq        = MulDivUnit_rand_seq::type_id::create("seq");
        seq.n_txns = n_txns;
        run_seq(seq);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// TC24: Divide-heavy
// ================================================================
class MulDivUnit_div_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_div_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_div_corner_seq corner;
        MulDivUnit_div_heavy_seq  heavy;
        phase.raise_objection(this);
        corner = MulDivUnit_div_corner_seq::type_id::create("corner");
        heavy  = MulDivUnit_div_heavy_seq::type_id::create("heavy");
        run_seq(corner);
        run_seq(heavy);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// TC25: Multiply-heavy
// ================================================================
class MulDivUnit_mul_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_mul_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_mul_corner_seq  corner;
        MulDivUnit_mul_extreme_seq extreme;
        phase.raise_objection(this);
        corner  = MulDivUnit_mul_corner_seq::type_id::create("corner");
        extreme = MulDivUnit_mul_extreme_seq::type_id::create("extreme");
        run_seq(corner);
        run_seq(extreme);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// TC26-TC32: Corner cases
// ================================================================
class MulDivUnit_corner_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_corner_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_corner_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_corner_seq::type_id::create("seq");
        run_seq(seq);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// TC33-TC35: Error/illegal
// ================================================================
class MulDivUnit_error_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_error_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_error_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_error_seq::type_id::create("seq");
        run_seq(seq);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// TC36-TC38: Stress
// ================================================================
class MulDivUnit_stress_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_stress_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_backtoback_all8_seq bb;
        MulDivUnit_div_zero_burst_seq  div0;
        MulDivUnit_stress_seq          stress;
        phase.raise_objection(this);
        bb     = MulDivUnit_backtoback_all8_seq::type_id::create("bb");
        div0   = MulDivUnit_div_zero_burst_seq::type_id::create("div0");
        stress = MulDivUnit_stress_seq::type_id::create("stress");
        run_seq(bb);
        run_seq(div0);
        run_seq(stress);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// Full regression
// ================================================================
class MulDivUnit_regression_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_regression_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_regression_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_regression_seq::type_id::create("seq");
        run_seq(seq);
        phase.drop_objection(this);
    endtask
endclass

`endif


// ================================================================
// Coverage boost test - runs after regression to hit remaining gaps
// ================================================================
class MulDivUnit_coverage_boost_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_coverage_boost_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_regression_seq reg_seq;
        MulDivUnit_coverage_boost_seq boost_seq;
        phase.raise_objection(this);
        // Run full regression first
        reg_seq = MulDivUnit_regression_seq::type_id::create("reg_seq");
        run_seq(reg_seq);
        // Then run coverage boost
        boost_seq = MulDivUnit_coverage_boost_seq::type_id::create("boost_seq");
        run_seq(boost_seq);
        phase.drop_objection(this);
    endtask
endclass

// ================================================================
// Final coverage fix test
// ================================================================
class MulDivUnit_final_fix_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_final_fix_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_regression_seq        reg_seq;
        MulDivUnit_final_coverage_fix_seq fix_seq;
        phase.raise_objection(this);
        reg_seq = MulDivUnit_regression_seq::type_id::create("reg_seq");
        run_seq(reg_seq);
        fix_seq = MulDivUnit_final_coverage_fix_seq::type_id::create("fix_seq");
        run_seq(fix_seq);
        phase.drop_objection(this);
    endtask
endclass
