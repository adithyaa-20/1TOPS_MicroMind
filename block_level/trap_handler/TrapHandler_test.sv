// ============================================================
// TrapHandler_test.sv — UVM Tests (35 th_* tests + base + full)
// Run one with +UVM_TESTNAME=th_no_trap_test, etc.
// Random transaction count: `TH_MAX_TXNS (25000), override: +TH_TXNS=<n>
// ============================================================

`include "header.vh"

`define TH_RUN(S) \
    begin S s_ = S::type_id::create("s_"); s_.start(env.agent.sequencer); end

`define TH_SWEEP(M) \
    begin TrapHandler_sweep_seq s_ = TrapHandler_sweep_seq::type_id::create("s_"); \
          s_.mode = M; s_.start(env.agent.sequencer); end

`define TH_RANDOM \
    begin TrapHandler_random_combo_seq s_ = TrapHandler_random_combo_seq::type_id::create("s_"); \
          s_.num_transactions = num_txns; s_.start(env.agent.sequencer); end

// ------------------------------------------------------------
// Common base for all th_* tests
// ------------------------------------------------------------
class TrapHandler_th_base_test extends uvm_test;

    `uvm_component_utils(TrapHandler_th_base_test)

    TrapHandler_env env;
    int unsigned    num_txns = `TH_MAX_TXNS;

    function new(string name = "TrapHandler_th_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = TrapHandler_env::type_id::create("env", this);
        void'($value$plusargs("TH_TXNS=%d", num_txns));
    endfunction

    virtual task run_body();
    endtask

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_body();
        #100;                         // let the monitor drain the last item
        phase.drop_objection(this);
    endtask

endclass : TrapHandler_th_base_test

`define TH_TEST_BEGIN(T) \
class T extends TrapHandler_th_base_test; \
    `uvm_component_utils(T) \
    function new(string name = `"T`", uvm_component parent = null); \
        super.new(name, parent); \
    endfunction \
    virtual task run_body();

`define TH_TEST_END endtask endclass

// ============================================================
// 1. Basic functionality and individual exceptions
// ============================================================
`TH_TEST_BEGIN(th_no_trap_test)
    `TH_RUN(TrapHandler_no_trap_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_instruction_access_fault_test)
    `TH_RUN(TrapHandler_iaf_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_illegal_instruction_test)
    `TH_RUN(TrapHandler_illegal_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_load_misaligned_test)
    `TH_RUN(TrapHandler_misalign_load_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_store_misaligned_test)
    `TH_RUN(TrapHandler_misalign_store_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_load_store_fault_test)
    `TH_RUN(TrapHandler_load_fault_seq)
    `TH_RUN(TrapHandler_store_fault_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_instruction_misaligned_test)
    `TH_RUN(TrapHandler_iam_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_ecall_ebreak_test)
    `TH_RUN(TrapHandler_ecall_seq)
    `TH_RUN(TrapHandler_ebreak_seq)
`TH_TEST_END

// ============================================================
// 2. Individual interrupts
// ============================================================
`TH_TEST_BEGIN(th_external_irq_test)
    `TH_RUN(TrapHandler_ext_irq_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_timer_irq_test)
    `TH_RUN(TrapHandler_timer_irq_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_software_irq_test)
    `TH_RUN(TrapHandler_sw_irq_seq)
`TH_TEST_END

// ============================================================
// 3. Masking / enable conditions
// ============================================================
`TH_TEST_BEGIN(th_global_irq_mask_test)
    `TH_RUN(TrapHandler_global_irq_mask_seq)
    `TH_RUN(TrapHandler_masked_irq_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_individual_irq_mask_test)
    `TH_RUN(TrapHandler_individual_irq_mask_seq)
    `TH_RUN(TrapHandler_masked_irq_seq)
    `TH_RUN(TrapHandler_mie_zero_cross_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_wrong_irq_enable_test)
    `TH_RUN(TrapHandler_wrong_irq_enable_seq)
    `TH_RUN(TrapHandler_cond_close_seq)
    `TH_RUN(TrapHandler_mie_zero_cross_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_irq_enable_cross_test)
    `TH_RUN(TrapHandler_irq_enable_cross_seq)
    `TH_RUN(TrapHandler_cond_close_seq)
    `TH_RUN(TrapHandler_mie_zero_cross_seq)
`TH_TEST_END

// ============================================================
// 4. Interrupt priority
// ============================================================
`TH_TEST_BEGIN(th_external_timer_priority_test)
    `TH_RUN(TrapHandler_ext_timer_prio_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_external_software_priority_test)
    `TH_RUN(TrapHandler_ext_sw_prio_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_timer_software_priority_test)
    `TH_RUN(TrapHandler_timer_sw_prio_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_all_irq_priority_test)
    `TH_RUN(TrapHandler_all_irq_prio_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_irq_exception_priority_test)
    `TH_RUN(TrapHandler_irq_exc_prio_seq)
    `TH_RUN(TrapHandler_priority_seq)
`TH_TEST_END

// ============================================================
// 5. Exception priority
// ============================================================
`TH_TEST_BEGIN(th_instruction_fault_priority_test)
    `TH_RUN(TrapHandler_iaf_prio_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_illegal_exception_priority_test)
    `TH_RUN(TrapHandler_illegal_prio_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_load_store_misaligned_priority_test)
    `TH_RUN(TrapHandler_ls_misaligned_prio_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_load_store_fault_priority_test)
    `TH_RUN(TrapHandler_ls_fault_prio_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_ecall_ebreak_priority_test)
    `TH_RUN(TrapHandler_ecall_ebreak_prio_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_all_exception_priority_test)
    `TH_RUN(TrapHandler_all_exception_prio_seq)
`TH_TEST_END

// ============================================================
// 6. PC selection and MTVAL
// ============================================================
`TH_TEST_BEGIN(th_pc_selection_test)
    `TH_SWEEP(0)
`TH_TEST_END

`TH_TEST_BEGIN(th_mtval_test)
    `TH_SWEEP(1)
`TH_TEST_END

`TH_TEST_BEGIN(th_distinct_pc_values_test)
    `TH_SWEEP(2)
`TH_TEST_END

// ============================================================
// 7. Trap outputs and control
// ============================================================
`TH_TEST_BEGIN(th_trap_code_test)
    `TH_SWEEP(3)
`TH_TEST_END

`TH_TEST_BEGIN(th_ie_trap_test)
    `TH_SWEEP(4)
`TH_TEST_END

`TH_TEST_BEGIN(th_trap_output_consistency_test)
    `TH_SWEEP(5)
`TH_TEST_END

// ============================================================
// 8. Boundary, toggle, random
// ============================================================
`TH_TEST_BEGIN(th_boundary_value_test)
    `TH_RUN(TrapHandler_boundary_seq)
    `TH_RUN(TrapHandler_zero_pc_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_toggle_coverage_test)
    `TH_RUN(TrapHandler_toggle_walk_seq)
    `TH_RUN(TrapHandler_pc_toggle_seq)
`TH_TEST_END

`TH_TEST_BEGIN(th_random_combination_test)
    `TH_RANDOM
`TH_TEST_END

// ============================================================
// Legacy base test — pure random, now TH_MAX_TXNS transactions
// ============================================================
class TrapHandler_base_test extends uvm_test;

    `uvm_component_utils(TrapHandler_base_test)

    TrapHandler_env env;
    int unsigned    num_txns = `TH_MAX_TXNS;

    function new(string name = "TrapHandler_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = TrapHandler_env::type_id::create("env", this);
        void'($value$plusargs("TH_TXNS=%d", num_txns));
    endfunction

    task run_phase(uvm_phase phase);
        TrapHandler_base_seq seq;
        phase.raise_objection(this);
        seq = TrapHandler_base_seq::type_id::create("seq");
        seq.num_transactions = num_txns;
        seq.start(env.agent.sequencer);
        #100;
        phase.drop_objection(this);
    endtask

endclass : TrapHandler_base_test

// ============================================================
// Full regression: all 35 tests' sequences + 25k random top-up
// ============================================================
`TH_TEST_BEGIN(TrapHandler_full_test)
    // 1-8
    `TH_RUN(TrapHandler_no_trap_seq)
    `TH_RUN(TrapHandler_iaf_seq)
    `TH_RUN(TrapHandler_illegal_seq)
    `TH_RUN(TrapHandler_misalign_load_seq)
    `TH_RUN(TrapHandler_misalign_store_seq)
    `TH_RUN(TrapHandler_load_fault_seq)
    `TH_RUN(TrapHandler_store_fault_seq)
    `TH_RUN(TrapHandler_iam_seq)
    `TH_RUN(TrapHandler_ecall_seq)
    `TH_RUN(TrapHandler_ebreak_seq)
    // 9-11
    `TH_RUN(TrapHandler_ext_irq_seq)
    `TH_RUN(TrapHandler_timer_irq_seq)
    `TH_RUN(TrapHandler_sw_irq_seq)
    // 12-15
    `TH_RUN(TrapHandler_global_irq_mask_seq)
    `TH_RUN(TrapHandler_individual_irq_mask_seq)
    `TH_RUN(TrapHandler_wrong_irq_enable_seq)
    `TH_RUN(TrapHandler_irq_enable_cross_seq)
    `TH_RUN(TrapHandler_masked_irq_seq)
    `TH_RUN(TrapHandler_cond_close_seq)
    `TH_RUN(TrapHandler_mie_zero_cross_seq)
    // 16-20
    `TH_RUN(TrapHandler_ext_timer_prio_seq)
    `TH_RUN(TrapHandler_ext_sw_prio_seq)
    `TH_RUN(TrapHandler_timer_sw_prio_seq)
    `TH_RUN(TrapHandler_all_irq_prio_seq)
    `TH_RUN(TrapHandler_irq_exc_prio_seq)
    `TH_RUN(TrapHandler_priority_seq)
    // 21-26
    `TH_RUN(TrapHandler_iaf_prio_seq)
    `TH_RUN(TrapHandler_illegal_prio_seq)
    `TH_RUN(TrapHandler_ls_misaligned_prio_seq)
    `TH_RUN(TrapHandler_ls_fault_prio_seq)
    `TH_RUN(TrapHandler_ecall_ebreak_prio_seq)
    `TH_RUN(TrapHandler_all_exception_prio_seq)
    // 27-32
    `TH_SWEEP(0)
    `TH_SWEEP(1)
    `TH_SWEEP(2)
    `TH_SWEEP(3)
    `TH_SWEEP(4)
    `TH_SWEEP(5)
    // 33-34
    `TH_RUN(TrapHandler_boundary_seq)
    `TH_RUN(TrapHandler_zero_pc_seq)
    `TH_RUN(TrapHandler_toggle_walk_seq)
    `TH_RUN(TrapHandler_pc_toggle_seq)
    // 35
    `TH_RANDOM
`TH_TEST_END
