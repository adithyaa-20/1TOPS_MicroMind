//=============================================================
// DataBus_test.sv
// DataBus_base_test builds the env and wires up common config.
// Every test-plan test case gets its own thin test class that
// just starts the matching sequence — selected at the command
// line via +UVM_TESTNAME=<class name>.
//=============================================================

`ifndef DATABUS_TEST_SV
`define DATABUS_TEST_SV

class DataBus_base_test extends uvm_test;

    `uvm_component_utils(DataBus_base_test)

    DataBus_env env;
    virtual DataBus_if vif;

    function new(string name = "DataBus_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual DataBus_if)::get(this, "", "vif", vif))
            `uvm_fatal("TEST", "virtual interface not set for DataBus_base_test")

        uvm_config_db#(virtual DataBus_if)::set(this, "env.agent.*",    "vif", vif);
        uvm_config_db#(virtual DataBus_if)::set(this, "env.coverage",   "vif", vif);

        env = DataBus_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction

    // Base run_phase left empty; concrete tests override it to
    // raise an objection, start their sequence, and drop it.

endclass

//=============================================================
// 5.1 Sanity — must be the first test run
//=============================================================
class DataBus_sanity_test extends DataBus_base_test;
    `uvm_component_utils(DataBus_sanity_test)
    function new(string name = "DataBus_sanity_test", uvm_component parent = null); super.new(name, parent); endfunction
    task run_phase(uvm_phase phase);
        DataBus_sanity_seq seq;
        phase.raise_objection(this);
        seq = DataBus_sanity_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask
endclass

//=============================================================
// 5.2 Directed
//=============================================================
`define DATABUS_SIMPLE_TEST(TEST_CLASS, SEQ_CLASS) \
class TEST_CLASS extends DataBus_base_test; \
    `uvm_component_utils(TEST_CLASS) \
    function new(string name, uvm_component parent = null); super.new(name, parent); endfunction \
    task run_phase(uvm_phase phase); \
        SEQ_CLASS seq; \
        phase.raise_objection(this); \
        seq = SEQ_CLASS::type_id::create("seq"); \
        seq.start(env.agent.sequencer); \
        phase.drop_objection(this); \
    endtask \
endclass

`DATABUS_SIMPLE_TEST(DataBus_dir_word_load_okay_test,            DataBus_dir_word_load_okay_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_byte_load_signed_test,          DataBus_dir_byte_load_signed_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_byte_load_unsigned_test,        DataBus_dir_byte_load_unsigned_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_half_load_sign_unsigned_test,   DataBus_dir_half_load_sign_unsigned_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_read_error_slverr_test,         DataBus_dir_read_error_slverr_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_byte_store_all_lanes_test,      DataBus_dir_byte_store_all_lanes_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_half_store_both_lanes_test,     DataBus_dir_half_store_both_lanes_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_word_store_test,                DataBus_dir_word_store_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_aw_before_w_test,                DataBus_dir_aw_before_w_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_w_before_aw_test,                DataBus_dir_w_before_aw_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_write_error_decerr_test,        DataBus_dir_write_error_decerr_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_misaligned_half_load_test,      DataBus_dir_misaligned_half_load_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_misaligned_word_store_test,     DataBus_dir_misaligned_word_store_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_simultaneous_rw_test,           DataBus_dir_simultaneous_rw_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_stall_across_states_test,       DataBus_dir_stall_across_states_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_async_reset_midtxn_test,        DataBus_dir_async_reset_midtxn_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_illegal_state_recovery_test,    DataBus_dir_illegal_state_recovery_seq)
`DATABUS_SIMPLE_TEST(DataBus_dir_ready_before_valid_test,        DataBus_dir_ready_before_valid_seq)
//=============================================================
// 5.3 Random
//=============================================================
`DATABUS_SIMPLE_TEST(DataBus_rand_req_axi_timing_test,   DataBus_rand_req_axi_timing_seq)
`DATABUS_SIMPLE_TEST(DataBus_rand_toggle_all_inputs_test, DataBus_rand_toggle_all_inputs_seq)

//=============================================================
// 5.4 Constrained Random
//=============================================================
`DATABUS_SIMPLE_TEST(DataBus_crand_size_align_test,   DataBus_crand_size_align_seq)
`DATABUS_SIMPLE_TEST(DataBus_crand_resp_latency_test, DataBus_crand_resp_latency_seq)

//=============================================================
// 5.5 Corner Cases
//=============================================================
`DATABUS_SIMPLE_TEST(DataBus_corn_addr_all_zero_test,          DataBus_corn_addr_all_zero_seq)
`DATABUS_SIMPLE_TEST(DataBus_corn_addr_max_test,                DataBus_corn_addr_max_seq)
`DATABUS_SIMPLE_TEST(DataBus_corn_half_addr_boundary_test,      DataBus_corn_half_addr_boundary_seq)
`DATABUS_SIMPLE_TEST(DataBus_corn_word_addr_all_offsets_test,   DataBus_corn_word_addr_all_offsets_seq)
`DATABUS_SIMPLE_TEST(DataBus_corn_aw_w_same_cycle_test,         DataBus_corn_aw_w_same_cycle_seq)
`DATABUS_SIMPLE_TEST(DataBus_corn_zero_wait_all_channels_test,  DataBus_corn_zero_wait_all_channels_seq)
`DATABUS_SIMPLE_TEST(DataBus_corn_back_to_back_load_store_test, DataBus_corn_back_to_back_load_store_seq)

//=============================================================
// 5.6 Error / Illegal Input
//=============================================================
`DATABUS_SIMPLE_TEST(DataBus_ill_rresp_exokay_test,          DataBus_ill_rresp_exokay_seq)
`DATABUS_SIMPLE_TEST(DataBus_ill_bresp_exokay_test,          DataBus_ill_bresp_exokay_seq)
`DATABUS_SIMPLE_TEST(DataBus_ill_forced_illegal_fsm_test,    DataBus_ill_forced_illegal_fsm_seq)
`DATABUS_SIMPLE_TEST(DataBus_ill_arvalid_never_acked_test,   DataBus_ill_arvalid_never_acked_seq)
`DATABUS_SIMPLE_TEST(DataBus_ill_w_never_acked_test,         DataBus_ill_w_never_acked_seq)

//=============================================================
// 5.7 Stress / Back-to-Back
//=============================================================
`DATABUS_SIMPLE_TEST(DataBus_str_continuous_min_latency_loads_test,  DataBus_str_continuous_min_latency_loads_seq)
`DATABUS_SIMPLE_TEST(DataBus_str_continuous_min_latency_stores_test, DataBus_str_continuous_min_latency_stores_seq)
`DATABUS_SIMPLE_TEST(DataBus_str_max_rate_mixed_test,                DataBus_str_max_rate_mixed_seq)

//=============================================================
// Full regression: runs every test-plan category back to back
// in a single simv invocation (sanity -> directed -> random ->
// constrained-random -> corner -> illegal -> stress). Useful as
// the default UVM_TESTNAME for run.sh's regression target.
//=============================================================
class DataBus_regression_test extends DataBus_base_test;
    `uvm_component_utils(DataBus_regression_test)
    function new(string name = "DataBus_regression_test", uvm_component parent = null); super.new(name, parent); endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        run_seq(DataBus_sanity_seq::type_id::create("seq"));

        run_seq(DataBus_dir_word_load_okay_seq::type_id::create("seq"));
        run_seq(DataBus_dir_byte_load_signed_seq::type_id::create("seq"));
        run_seq(DataBus_dir_byte_load_unsigned_seq::type_id::create("seq"));
        run_seq(DataBus_dir_half_load_sign_unsigned_seq::type_id::create("seq"));
        run_seq(DataBus_dir_read_error_slverr_seq::type_id::create("seq"));
        run_seq(DataBus_dir_byte_store_all_lanes_seq::type_id::create("seq"));
        run_seq(DataBus_dir_half_store_both_lanes_seq::type_id::create("seq"));
        run_seq(DataBus_dir_word_store_seq::type_id::create("seq"));
        run_seq(DataBus_dir_aw_before_w_seq::type_id::create("seq"));
        run_seq(DataBus_dir_w_before_aw_seq::type_id::create("seq"));
        run_seq(DataBus_dir_write_error_decerr_seq::type_id::create("seq"));
        run_seq(DataBus_dir_misaligned_half_load_seq::type_id::create("seq"));
        run_seq(DataBus_dir_misaligned_word_store_seq::type_id::create("seq"));
        run_seq(DataBus_dir_simultaneous_rw_seq::type_id::create("seq"));
        run_seq(DataBus_dir_stall_across_states_seq::type_id::create("seq"));
        run_seq(DataBus_dir_async_reset_midtxn_seq::type_id::create("seq"));
        run_seq(DataBus_dir_illegal_state_recovery_seq::type_id::create("seq"));

        run_seq(DataBus_rand_req_axi_timing_seq::type_id::create("seq"));
        run_seq(DataBus_rand_toggle_all_inputs_seq::type_id::create("seq"));

        run_seq(DataBus_crand_size_align_seq::type_id::create("seq"));
        run_seq(DataBus_crand_resp_latency_seq::type_id::create("seq"));

        run_seq(DataBus_corn_addr_all_zero_seq::type_id::create("seq"));
        run_seq(DataBus_corn_addr_max_seq::type_id::create("seq"));
        run_seq(DataBus_corn_half_addr_boundary_seq::type_id::create("seq"));
        run_seq(DataBus_corn_word_addr_all_offsets_seq::type_id::create("seq"));
        run_seq(DataBus_corn_aw_w_same_cycle_seq::type_id::create("seq"));
        run_seq(DataBus_corn_zero_wait_all_channels_seq::type_id::create("seq"));
        run_seq(DataBus_corn_back_to_back_load_store_seq::type_id::create("seq"));

        run_seq(DataBus_ill_rresp_exokay_seq::type_id::create("seq"));
        run_seq(DataBus_ill_bresp_exokay_seq::type_id::create("seq"));
        run_seq(DataBus_ill_forced_illegal_fsm_seq::type_id::create("seq"));
        run_seq(DataBus_ill_arvalid_never_acked_seq::type_id::create("seq"));
        run_seq(DataBus_ill_w_never_acked_seq::type_id::create("seq"));

        run_seq(DataBus_str_continuous_min_latency_loads_seq::type_id::create("seq"));
        run_seq(DataBus_str_continuous_min_latency_stores_seq::type_id::create("seq"));
        run_seq(DataBus_str_max_rate_mixed_seq::type_id::create("seq"));
        run_seq(DataBus_dir_illegal_state_recovery_seq::type_id::create("seq"));
        run_seq(DataBus_dir_ready_before_valid_seq::type_id::create("seq"));
        phase.drop_objection(this);
    endtask

    task run_seq(DataBus_base_seq seq);
       `uvm_info("REGRESSION", $sformatf("STARTING: %s @ %0t", seq.get_type_name(), $time), UVM_LOW)
        seq.start(env.agent.sequencer);
       `uvm_info("REGRESSION", $sformatf("FINISHED: %s @ %0t", seq.get_type_name(), $time), UVM_LOW)
    endtask
endclass

`endif // DATABUS_TEST_SV
