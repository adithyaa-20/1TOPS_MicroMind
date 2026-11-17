// =============================================================================
// CsrUnit_test.sv
// csr_base_test + one thin test class per vseq.
// RTL-sync changes: tests registered for TC47/TC48 and the new TC50-TC62,
// plus counter / rev3 regression tests; small drain delay before dropping the
// objection so the last monitor samples reach the scoreboard.
// =============================================================================

class csr_base_test extends uvm_test;
    `uvm_component_utils(csr_base_test)

    csr_env            env;
    virtual CsrUnit_if vif;

    function new(string name = "csr_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = csr_env::type_id::create("env", this);
        if (!uvm_config_db#(virtual CsrUnit_if)::get(this, "", "vif", vif))
            `uvm_fatal("TEST", "virtual interface not set for csr_base_test")
    endfunction

    virtual function csr_vseq_base create_vseq();
        `uvm_fatal("TEST", "create_vseq() must be overridden")
        return null;
    endfunction

    task run_phase(uvm_phase phase);
        csr_vseq_base vseq;
        phase.raise_objection(this);

        vseq          = create_vseq();
        vseq.p_decode = env.decode_agt.sequencer;
        vseq.p_trap   = env.trap_agt.sequencer;
        vseq.p_irq    = env.irq_agt.sequencer;
        vseq.vif      = vif;
        vseq.start(null);

        repeat (4) @(posedge vif.clk);   // drain: let last samples reach the scoreboard
        phase.drop_objection(this);
    endtask

endclass : csr_base_test


`define CSR_TEST(TEST_NAME, VSEQ_TYPE) \
class TEST_NAME extends csr_base_test; \
    `uvm_component_utils(TEST_NAME) \
    function new(string name = `"TEST_NAME`", uvm_component parent = null); \
        super.new(name, parent); \
    endfunction \
    virtual function csr_vseq_base create_vseq(); \
        VSEQ_TYPE v = VSEQ_TYPE::type_id::create("vseq"); \
        return v; \
    endfunction \
endclass : TEST_NAME

// 5.1 Sanity
`CSR_TEST(test_tc01_sanity_reset, vseq_tc01_sanity_reset)

// 5.2 Directed
`CSR_TEST(test_tc02_mstatus_write,               vseq_tc02_mstatus_write)
`CSR_TEST(test_tc03_mie_set,                      vseq_tc03_mie_set)
`CSR_TEST(test_tc04_mie_clear,                    vseq_tc04_mie_clear)
`CSR_TEST(test_tc05_mtvec_direct,                 vseq_tc05_mtvec_direct)
`CSR_TEST(test_tc06_mtvec_vectored,               vseq_tc06_mtvec_vectored)
`CSR_TEST(test_tc07_mtvec_reserved_block,         vseq_tc07_mtvec_reserved_block)
`CSR_TEST(test_tc08_mepc_alignment,               vseq_tc08_mepc_alignment)
`CSR_TEST(test_tc09_mscratch_rw,                  vseq_tc09_mscratch_rw)
`CSR_TEST(test_tc10_mip_readonly,                 vseq_tc10_mip_readonly)
`CSR_TEST(test_tc11_trapentry_exception,          vseq_tc11_trapentry_exception)
`CSR_TEST(test_tc12_trapentry_interrupt,          vseq_tc12_trapentry_interrupt)
`CSR_TEST(test_tc13_mret,                         vseq_tc13_mret)
`CSR_TEST(test_tc14_trappc_direct,                vseq_tc14_trappc_direct)
`CSR_TEST(test_tc15_trappc_vectored_irq,          vseq_tc15_trappc_vectored_irq)
`CSR_TEST(test_tc16_trappc_vectored_exception,    vseq_tc16_trappc_vectored_exception)
`CSR_TEST(test_tc17_csr_op_noop,                  vseq_tc17_csr_op_noop)
`CSR_TEST(test_tc18_irq_lines_mip,                vseq_tc18_irq_lines_mip)
`CSR_TEST(test_tc19_priority_trap_over_write,     vseq_tc19_priority_trap_over_write)
`CSR_TEST(test_tc20_priority_mret_over_write,     vseq_tc20_priority_mret_over_write)
`CSR_TEST(test_tc21_priority_trap_over_mret,      vseq_tc21_priority_trap_over_mret)

// 5.3 Random
`CSR_TEST(test_tc22_random_unconstrained,         vseq_tc22_random_unconstrained)
`CSR_TEST(test_tc23_random_unconstrained_50k,     vseq_tc23_random_unconstrained_50k)

// 5.4 Constrained random
`CSR_TEST(test_tc24_crand_round_robin,            vseq_tc24_crand_round_robin)
`CSR_TEST(test_tc25_crand_trap_heavy,             vseq_tc25_crand_trap_heavy)
`CSR_TEST(test_tc26_crand_irq_pattern,            vseq_tc26_crand_irq_pattern)
`CSR_TEST(test_tc27_crand_mtvec_mode_toggle,      vseq_tc27_crand_mtvec_mode_toggle)
`CSR_TEST(test_tc28_crand_priority_storm,         vseq_tc28_crand_priority_storm)
`CSR_TEST(test_tc29_crand_mie_gate,               vseq_tc29_crand_mie_gate)

// 5.5 Corner
`CSR_TEST(test_tc30_corner_reset_mid_trap,        vseq_tc30_corner_reset_mid_trap)
`CSR_TEST(test_tc31_corner_allcsr_allones,        vseq_tc31_corner_allcsr_allones)
`CSR_TEST(test_tc32_corner_mtvec_maxbase,         vseq_tc32_corner_mtvec_maxbase)
`CSR_TEST(test_tc33_corner_mtvec_vectored_maxcause, vseq_tc33_corner_mtvec_vectored_maxcause)
`CSR_TEST(test_tc34_corner_mcause_interrupt_bit,  vseq_tc34_corner_mcause_interrupt_bit)
`CSR_TEST(test_tc35_corner_mepc_zero_pc,          vseq_tc35_corner_mepc_zero_pc)
`CSR_TEST(test_tc36_corner_consecutive_traps,     vseq_tc36_corner_consecutive_traps)
`CSR_TEST(test_tc37_corner_mret_without_prior_trap, vseq_tc37_corner_mret_without_prior_trap)
`CSR_TEST(test_tc38_corner_unimplemented_csr,     vseq_tc38_corner_unimplemented_csr)

// 5.6 Error / illegal
`CSR_TEST(test_tc39_illegal_simult_excp_interrupt, vseq_tc39_illegal_simult_excp_interrupt)
`CSR_TEST(test_tc40_illegal_funct3_default,       vseq_tc40_illegal_funct3_default)
`CSR_TEST(test_tc41_illegal_mip_write_attempt,    vseq_tc41_illegal_mip_write_attempt)
`CSR_TEST(test_tc42_illegal_alloutputs_noxz,      vseq_tc42_illegal_alloutputs_noxz)

// 5.7 Stress
`CSR_TEST(test_tc43_stress_rapid_csr_cycle,       vseq_tc43_stress_rapid_csr_cycle)
`CSR_TEST(test_tc44_stress_trap_mret_chain,       vseq_tc44_stress_trap_mret_chain)
`CSR_TEST(test_tc45_stress_irq_flapping,          vseq_tc45_stress_irq_flapping)
`CSR_TEST(test_tc46_stress_max_duration,          vseq_tc46_stress_max_duration)

// Coverage-closure vseqs (previously only reachable through the rev2 regression)
`CSR_TEST(test_tc47_toggle_unused_addr_bits,      vseq_tc47_toggle_unused_addr_bits)
`CSR_TEST(test_tc48_noop_cross_closure,           vseq_tc48_noop_cross_closure)

// 5.8 Full regression TC01-TC46
`CSR_TEST(csr_regression_test,                    vseq_csr_regression)

// Mux tests
`CSR_TEST(test_mux_tc17_imm0_write_rd1,            vseq_mux_tc17_imm0_write_rd1)
`CSR_TEST(test_mux_tc18_imm1_write_zimm_max,       vseq_mux_tc18_imm1_write_zimm_max)
`CSR_TEST(test_mux_tc19_imm1_zero_zimm,            vseq_mux_tc19_imm1_zero_zimm)
`CSR_TEST(test_mux_tc20_imm1_set_zimm,             vseq_mux_tc20_imm1_set_zimm)
`CSR_TEST(test_mux_tc21_imm1_clear_zimm,           vseq_mux_tc21_imm1_clear_zimm)
`CSR_TEST(test_mux_tc22_imm0_vs_imm1_same_result,  vseq_mux_tc22_imm0_vs_imm1_same_result)
`CSR_TEST(test_mux_tc23_imm1_all_zimm_values,      vseq_mux_tc23_imm1_all_zimm_values)
`CSR_TEST(test_mux_tc24_toggle_between_ops,        vseq_mux_tc24_toggle_between_ops)
`CSR_TEST(test_mux_tc29_crand_all_zimm,            vseq_mux_tc29_crand_all_zimm)
`CSR_TEST(test_mux_tc35_corner_maxzimm_allones_rd1, vseq_mux_tc35_corner_maxzimm_allones_rd1)
`CSR_TEST(test_mux_tc36_corner_maxrd1_zerozimm,    vseq_mux_tc36_corner_maxrd1_zerozimm)
`CSR_TEST(test_mux_tc37_corner_toggle_at_reset,    vseq_mux_tc37_corner_toggle_at_reset)
`CSR_TEST(test_mux_tc38_corner_imm1_during_trap,   vseq_mux_tc38_corner_imm1_during_trap)
`CSR_TEST(test_mux_tc44_illegal_upper_rd1_ignored, vseq_mux_tc44_illegal_upper_rd1_ignored)
`CSR_TEST(test_mux_tc49_stress_toggle_fullspeed,   vseq_mux_tc49_stress_toggle_fullspeed)

`CSR_TEST(csr_mux_regression_test,                 vseq_csr_mux_regression)

// Rev 3: counters / mstatus WARL / direct-only mtvec / long mixed random
`CSR_TEST(test_tc50_cnt_reset_values,              vseq_tc50_cnt_reset_values)
`CSR_TEST(test_tc51_mcycle_free_run,               vseq_tc51_mcycle_free_run)
`CSR_TEST(test_tc52_minstret_commit,               vseq_tc52_minstret_commit)
`CSR_TEST(test_tc53_mcycle_write,                  vseq_tc53_mcycle_write)
`CSR_TEST(test_tc54_minstret_write,                vseq_tc54_minstret_write)
`CSR_TEST(test_tc55_cnt_rollover,                  vseq_tc55_cnt_rollover)
`CSR_TEST(test_tc56_cnt_write_priority,            vseq_tc56_cnt_write_priority)
`CSR_TEST(test_tc57_cnt_set_clear,                 vseq_tc57_cnt_set_clear)
`CSR_TEST(test_tc58_cnt_trap_reset,                vseq_tc58_cnt_trap_reset)
`CSR_TEST(test_tc59_mstatus_mpp_warl,              vseq_tc59_mstatus_mpp_warl)
`CSR_TEST(test_tc60_mtvec_direct_only,             vseq_tc60_mtvec_direct_only)
`CSR_TEST(test_tc61_mixed_random_5k,               vseq_tc61_mixed_random_5k)
`CSR_TEST(test_tc62_cnt_random_10k,                vseq_tc62_cnt_random_10k)

`CSR_TEST(csr_cnt_regression_test,                 vseq_csr_cnt_regression)

// Combined regressions
`CSR_TEST(csr_regression_test_rev2,                vseq_csr_regression_rev2)
`CSR_TEST(csr_regression_test_rev3,                vseq_csr_regression_rev3)
