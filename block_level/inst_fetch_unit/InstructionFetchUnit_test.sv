//=============================================================================
// InstructionFetchUnit_test.sv
// One uvm_test per test case (group), selected via +UVM_TESTNAME=<name>.
//=============================================================================
`ifndef INSTRUCTIONFETCHUNIT_TEST_SV
`define INSTRUCTIONFETCHUNIT_TEST_SV

class InstructionFetchUnit_base_test extends uvm_test;

  `uvm_component_utils(InstructionFetchUnit_base_test)

  InstructionFetchUnit_env env;

  function new(string name = "InstructionFetchUnit_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = InstructionFetchUnit_env::type_id::create("env", this);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction

  virtual task run_seq(uvm_sequence_base seq, uvm_phase phase);
    phase.raise_objection(this);
    seq.start(env.agent.sequencer);
    phase.drop_objection(this);
  endtask

endclass

//------------------------------------------------------------------
// Default / regression test: runs the full directed+corner+illegal suite
//------------------------------------------------------------------
class InstructionFetchUnit_regression_test extends InstructionFetchUnit_base_test;
  `uvm_component_utils(InstructionFetchUnit_regression_test)
  function new(string name = "InstructionFetchUnit_regression_test", uvm_component parent = null); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase);
    InstructionFetchUnit_full_directed_regression_seq seq = InstructionFetchUnit_full_directed_regression_seq::type_id::create("seq");
    run_seq(seq, phase);
  endtask
endclass

//------------------------------------------------------------------
// 5.1 Sanity
//------------------------------------------------------------------
class InstructionFetchUnit_sanity_test extends InstructionFetchUnit_base_test;
  `uvm_component_utils(InstructionFetchUnit_sanity_test)
  function new(string name = "InstructionFetchUnit_sanity_test", uvm_component parent = null); super.new(name, parent); endfunction
  task run_phase(uvm_phase phase);
    InstructionFetchUnit_sanity_basic_fetch_seq seq = InstructionFetchUnit_sanity_basic_fetch_seq::type_id::create("seq");
    run_seq(seq, phase);
  endtask
endclass

//------------------------------------------------------------------
// 5.2 Directed (one test per TC)
//------------------------------------------------------------------
`define IFU_DIRECTED_TEST(TEST_NAME, SEQ_CLASS) \
class TEST_NAME extends InstructionFetchUnit_base_test; \
  `uvm_component_utils(TEST_NAME) \
  function new(string name = `"TEST_NAME`", uvm_component parent = null); super.new(name, parent); endfunction \
  task run_phase(uvm_phase phase); \
    SEQ_CLASS seq = SEQ_CLASS::type_id::create("seq"); \
    run_seq(seq, phase); \
  endtask \
endclass

`IFU_DIRECTED_TEST(InstructionFetchUnit_basic_okay_fetch_test,           InstructionFetchUnit_dir_basic_okay_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_axi_error_slverr_test,           InstructionFetchUnit_dir_axi_error_slverr_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_axi_error_decerr_test,           InstructionFetchUnit_dir_axi_error_decerr_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_flush_in_addr_test,              InstructionFetchUnit_dir_flush_in_addr_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_flush_in_wait_r_test,            InstructionFetchUnit_dir_flush_in_wait_r_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_flush_pending_multi_cycle_test,  InstructionFetchUnit_dir_flush_pending_multi_cycle_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_back_to_back_fetch_test,         InstructionFetchUnit_dir_back_to_back_fetch_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_stall_across_states_test,        InstructionFetchUnit_dir_stall_across_states_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_async_reset_midtransaction_test, InstructionFetchUnit_dir_async_reset_midtransaction_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_async_reset_in_addr_test,        InstructionFetchUnit_dir_async_reset_in_addr_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_illegal_state_recovery_test,     InstructionFetchUnit_dir_illegal_state_recovery_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_pc_change_midtransaction_test,   InstructionFetchUnit_dir_pc_change_midtransaction_seq)

//------------------------------------------------------------------
// 5.3 Random
//------------------------------------------------------------------
`IFU_DIRECTED_TEST(InstructionFetchUnit_random_axi_timing_test,      InstructionFetchUnit_rand_axi_timing_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_random_pc_flush_toggle_test, InstructionFetchUnit_rand_pc_flush_toggle_seq)

//------------------------------------------------------------------
// 5.4 Constrained Random
//------------------------------------------------------------------
`IFU_DIRECTED_TEST(InstructionFetchUnit_weighted_rresp_mix_test,        InstructionFetchUnit_crand_weighted_rresp_mix_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_bus_latency_and_flush_mix_test, InstructionFetchUnit_crand_bus_latency_and_flush_mix_seq)

//------------------------------------------------------------------
// 5.5 Corner Cases
//------------------------------------------------------------------
`IFU_DIRECTED_TEST(InstructionFetchUnit_pc_all_zero_test,                       InstructionFetchUnit_corn_pc_all_zero_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_pc_all_ones_test,                       InstructionFetchUnit_corn_pc_all_ones_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_flush_same_cycle_as_ar_handshake_test,  InstructionFetchUnit_corn_flush_same_cycle_as_ar_handshake_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_flush_same_cycle_as_r_handshake_test,   InstructionFetchUnit_corn_flush_same_cycle_as_r_handshake_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_back_to_back_flushes_test,             InstructionFetchUnit_corn_back_to_back_flushes_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_zero_wait_handshakes_test,             InstructionFetchUnit_corn_zero_wait_handshakes_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_early_rvalid_test,                     InstructionFetchUnit_dir_early_rvalid_seq)

//------------------------------------------------------------------
// 5.6 Error / Illegal Input
//------------------------------------------------------------------
`IFU_DIRECTED_TEST(InstructionFetchUnit_rresp_exokay_on_axi_lite_test, InstructionFetchUnit_ill_rresp_exokay_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_forced_illegal_fsm_state_test, InstructionFetchUnit_ill_forced_illegal_fsm_state_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_arvalid_never_acked_test,      InstructionFetchUnit_ill_arvalid_never_acked_seq)

//------------------------------------------------------------------
// 5.7 Stress / Back-to-Back
//------------------------------------------------------------------
`IFU_DIRECTED_TEST(InstructionFetchUnit_continuous_min_latency_fetch_test, InstructionFetchUnit_stress_continuous_min_latency_fetch_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_continuous_flush_toggle_test,      InstructionFetchUnit_stress_continuous_flush_toggle_seq)
`IFU_DIRECTED_TEST(InstructionFetchUnit_max_rate_errors_and_flushes_test,  InstructionFetchUnit_stress_max_rate_errors_and_flushes_seq)

`endif
