`ifndef MULDIVUNIT_TEST_SV
`define MULDIVUNIT_TEST_SV

// ================================================================
// Base test
//   +UVM_TESTCOUNT=<n>   overrides n_txns     (loop iterations)
//   +UVM_EXTRA=<n>       overrides extra_txns (bulk traffic added
//                        after the original sequences of old tests)
// ================================================================
class MulDivUnit_base_test extends uvm_test;
    `uvm_component_utils(MulDivUnit_base_test)
    MulDivUnit_env env;

    int unsigned n_txns     = 60;
    int unsigned extra_txns = 60;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = MulDivUnit_env::type_id::create("env", this);
        void'($value$plusargs("UVM_TESTCOUNT=%0d", n_txns));
        void'($value$plusargs("UVM_EXTRA=%0d",     extra_txns));
    endfunction

    // Keep the run phase open ~100 cycles after the last item so the
    // monitor/scoreboard still see the final transaction.
    bit drained = 1'b0;
    function void phase_ready_to_end(uvm_phase phase);
        if (phase.get_name() == "run" && !drained) begin
            drained = 1'b1;
            phase.raise_objection(this, "drain");
            fork
                begin
                    #1000ns;
                    phase.drop_objection(this, "drain");
                end
            join_none
        end
    endfunction

    task run_seq(uvm_sequence_base seq);
        seq.start(env.agent.sequencer);
    endtask

    // bulk traffic: mode 0 mixed | 1 DIV | 2 MUL | 3 +hold | 4 +resets | 5 corner
    task run_extra(int unsigned mode, int unsigned n = 0);
        MulDivUnit_extra_seq s;
        s = MulDivUnit_extra_seq::type_id::create("extra_seq");
        s.n_txns = (n == 0) ? extra_txns : n;
        s.mode   = mode;
        run_seq(s);
    endtask
endclass


// ================================================================
// TC01: Sanity
// ================================================================
class MulDivUnit_sanity_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_sanity_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
        extra_txns = 40;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_sanity_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_sanity_seq::type_id::create("seq");
        run_seq(seq);
        run_extra(0);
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
        extra_txns = 120;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_directed_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_directed_seq::type_id::create("seq");
        run_seq(seq);
        run_extra(5);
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
        extra_txns = 120;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_reset_mid_op_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_reset_mid_op_seq::type_id::create("seq");
        run_seq(seq);
        run_extra(4);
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
        extra_txns = 100;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_backtoback_block_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_backtoback_block_seq::type_id::create("seq");
        run_seq(seq);
        run_extra(0);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// TC22: Pure random (200 -> 1000)
// ================================================================
class MulDivUnit_pure_rand_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_pure_rand_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
        n_txns = 1000;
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
// TC23: Constrained random (400 -> 2000)
// ================================================================
class MulDivUnit_rand_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_rand_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
        n_txns = 2000;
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
        extra_txns = 150;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_div_corner_seq corner;
        MulDivUnit_div_heavy_seq  heavy;
        phase.raise_objection(this);
        corner = MulDivUnit_div_corner_seq::type_id::create("corner");
        heavy  = MulDivUnit_div_heavy_seq::type_id::create("heavy");
        run_seq(corner);
        run_seq(heavy);
        run_extra(1);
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
        extra_txns = 150;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_mul_corner_seq  corner;
        MulDivUnit_mul_extreme_seq extreme;
        phase.raise_objection(this);
        corner  = MulDivUnit_mul_corner_seq::type_id::create("corner");
        extreme = MulDivUnit_mul_extreme_seq::type_id::create("extreme");
        run_seq(corner);
        run_seq(extreme);
        run_extra(2);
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
        extra_txns = 150;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_corner_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_corner_seq::type_id::create("seq");
        run_seq(seq);
        run_extra(5);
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
        extra_txns = 100;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_error_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_error_seq::type_id::create("seq");
        run_seq(seq);
        run_extra(0);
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
        extra_txns = 200;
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
        run_extra(3);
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
        extra_txns = 300;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_regression_seq seq;
        phase.raise_objection(this);
        seq = MulDivUnit_regression_seq::type_id::create("seq");
        run_seq(seq);
        run_extra(0);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// Coverage boost test
// ================================================================
class MulDivUnit_coverage_boost_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_coverage_boost_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
        extra_txns = 200;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_regression_seq     reg_seq;
        MulDivUnit_coverage_boost_seq boost_seq;
        phase.raise_objection(this);
        reg_seq = MulDivUnit_regression_seq::type_id::create("reg_seq");
        run_seq(reg_seq);
        boost_seq = MulDivUnit_coverage_boost_seq::type_id::create("boost_seq");
        run_seq(boost_seq);
        run_extra(5);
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
        extra_txns = 200;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_regression_seq         reg_seq;
        MulDivUnit_final_coverage_fix_seq fix_seq;
        phase.raise_objection(this);
        reg_seq = MulDivUnit_regression_seq::type_id::create("reg_seq");
        run_seq(reg_seq);
        fix_seq = MulDivUnit_final_coverage_fix_seq::type_id::create("fix_seq");
        run_seq(fix_seq);
        run_extra(0);
        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// Isolated hold_req test (driver hold_req timing / op_issued)
// FAIL must be 0 in the scoreboard "Latency:" line.
// ================================================================
class MulDivUnit_hold_req_isolated_test extends MulDivUnit_base_test;
    `uvm_component_utils(MulDivUnit_hold_req_isolated_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
        extra_txns = 100;
    endfunction
    task run_phase(uvm_phase phase);
        MulDivUnit_req_while_busy_seq          held_basic;
        MulDivUnit_op_issued_full_coverage_seq held_full;
        MulDivUnit_directed_seq                sanity_after;

        phase.raise_objection(this);

        held_basic = MulDivUnit_req_while_busy_seq::type_id::create("held_basic");
        run_seq(held_basic);

        sanity_after = MulDivUnit_directed_seq::type_id::create("sanity_after_basic");
        run_seq(sanity_after);

        held_full = MulDivUnit_op_issued_full_coverage_seq::type_id::create("held_full");
        run_seq(held_full);

        sanity_after = MulDivUnit_directed_seq::type_id::create("sanity_after_full");
        run_seq(sanity_after);

        run_extra(3);

        phase.drop_objection(this);
    endtask
endclass


// ================================================================
// NEW TESTS (TC16-TC44 in the new numbering).
// MD_SEQ_TEST(test_name, sequence_class, default_n_txns, config)
// ================================================================
`define MD_SEQ_TEST(TNAME, SEQ, NTX, CFG) \
class TNAME extends MulDivUnit_base_test; \
    `uvm_component_utils(TNAME) \
    function new(string name, uvm_component parent); \
        super.new(name, parent); \
        n_txns = NTX; \
    endfunction \
    task run_phase(uvm_phase phase); \
        SEQ seq; \
        phase.raise_objection(this); \
        seq = SEQ::type_id::create("seq"); \
        seq.n_txns = n_txns; \
        CFG \
        run_seq(seq); \
        phase.drop_objection(this); \
    endtask \
endclass

// 16-23 : per-opcode result tests (8 directed + n_txns random)
`MD_SEQ_TEST(MulDivUnit_mul_result_test,          MulDivUnit_op_result_seq, 64, seq.op_sel = 0;)
`MD_SEQ_TEST(MulDivUnit_mulh_result_test,         MulDivUnit_op_result_seq, 64, seq.op_sel = 1;)
`MD_SEQ_TEST(MulDivUnit_mulu_result_test,         MulDivUnit_op_result_seq, 64, seq.op_sel = 2;)
`MD_SEQ_TEST(MulDivUnit_mulsu_result_test,        MulDivUnit_op_result_seq, 64, seq.op_sel = 3;)
`MD_SEQ_TEST(MulDivUnit_div_signed_result_test,   MulDivUnit_op_result_seq, 64, seq.op_sel = 4;)
`MD_SEQ_TEST(MulDivUnit_div_unsigned_result_test, MulDivUnit_op_result_seq, 64, seq.op_sel = 5;)
`MD_SEQ_TEST(MulDivUnit_rem_signed_result_test,   MulDivUnit_op_result_seq, 64, seq.op_sel = 6;)
`MD_SEQ_TEST(MulDivUnit_rem_unsigned_result_test, MulDivUnit_op_result_seq, 64, seq.op_sel = 7;)

// 24-27 : shortcut tests
`MD_SEQ_TEST(MulDivUnit_mul_shortcut_test,          MulDivUnit_shortcut_seq, 64, seq.mode = 0;)
`MD_SEQ_TEST(MulDivUnit_div_shortcut_test,          MulDivUnit_shortcut_seq, 64, seq.mode = 1;)
`MD_SEQ_TEST(MulDivUnit_div_unsigned_shortcut_test, MulDivUnit_shortcut_seq, 48, seq.mode = 2;)
`MD_SEQ_TEST(MulDivUnit_div_signed_shortcut_test,   MulDivUnit_shortcut_seq, 48, seq.mode = 3;)

// 28-29 : iteration tests
`MD_SEQ_TEST(MulDivUnit_mul_iteration_test, MulDivUnit_iteration_seq, 64, seq.mode = 0;)
`MD_SEQ_TEST(MulDivUnit_div_iteration_test, MulDivUnit_iteration_seq, 64, seq.mode = 1;)

// 30-31 : bit pattern tests
`MD_SEQ_TEST(MulDivUnit_mul_bit_pattern_test, MulDivUnit_bit_pattern_seq, 64, seq.mode = 0;)
`MD_SEQ_TEST(MulDivUnit_div_bit_pattern_test, MulDivUnit_bit_pattern_seq, 64, seq.mode = 1;)

// 32-36 : md_req / hold / back-to-back / latching / idle
`MD_SEQ_TEST(MulDivUnit_md_req_once_test,        MulDivUnit_md_req_once_seq,        48, /*none*/)
`MD_SEQ_TEST(MulDivUnit_hold_instruction_test,   MulDivUnit_hold_instruction_seq,   24, /*none*/)
`MD_SEQ_TEST(MulDivUnit_back_to_back_opcode_test,MulDivUnit_back_to_back_opcode_seq,64, /*none*/)
`MD_SEQ_TEST(MulDivUnit_operand_latching_test,   MulDivUnit_operand_latching_seq,   48, /*none*/)
`MD_SEQ_TEST(MulDivUnit_idle_transition_test,    MulDivUnit_idle_transition_seq,    24, /*none*/)

// 37-40 : reset tests
`MD_SEQ_TEST(MulDivUnit_reset_idle_test,     MulDivUnit_reset_sweep_seq, 24, seq.mode = 0;)
`MD_SEQ_TEST(MulDivUnit_reset_mul_test,      MulDivUnit_reset_sweep_seq, 36, seq.mode = 1;)
`MD_SEQ_TEST(MulDivUnit_reset_div_test,      MulDivUnit_reset_sweep_seq, 36, seq.mode = 2;)
`MD_SEQ_TEST(MulDivUnit_reset_shortcut_test, MulDivUnit_reset_sweep_seq, 24, seq.mode = 3;)

// 41-44 : stability / invalid / recovery / re-issue
`MD_SEQ_TEST(MulDivUnit_result_stability_test,        MulDivUnit_result_stability_seq,        32, /*none*/)
`MD_SEQ_TEST(MulDivUnit_invalid_alu_ctrl_test,        MulDivUnit_invalid_alu_ctrl_seq,        64, /*none*/)
`MD_SEQ_TEST(MulDivUnit_recovery_after_invalid_test,  MulDivUnit_recovery_after_invalid_seq,  32, /*none*/)
`MD_SEQ_TEST(MulDivUnit_same_instruction_reissue_test,MulDivUnit_same_instruction_reissue_seq,32, /*none*/)

`endif
