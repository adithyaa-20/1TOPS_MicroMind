// ===================== ADDED TESTS =====================

class databus_ext_base_test extends databus_base_test;
    `uvm_component_utils(databus_ext_base_test)
    function new(string name = "databus_ext_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    // Runs one request sequence against BFM streams sized to its exact bus traffic.
    task run_one(req_dir_seq rs, int rmode = 0, int dmode = 0, int err_pct = 0, int max_d = 0);
        axi_ext_seq  r_s, w_s;
        int unsigned nr, nw;
        rs.counts(nr, nw);
        r_s = axi_ext_seq::type_id::create("r_s");
        w_s = axi_ext_seq::type_id::create("w_s");
        r_s.num_txns = nr; r_s.rmode = rmode; r_s.dmode = dmode; r_s.err_pct = err_pct; r_s.max_d = max_d;
        w_s.num_txns = nw; w_s.rmode = rmode; w_s.dmode = dmode; w_s.err_pct = err_pct; w_s.max_d = max_d;
        fork
            r_s.start(env.vsqr.axi_r_sqr);
            w_s.start(env.vsqr.axi_w_sqr);
            rs.start(env.vsqr.req_sqr);
        join
        #2000;
    endtask

    // Wait for the FSM to reach state st, force reset, check it returns to IDLE.
    task reset_from_state(bit [2:0] st);
        fork : wait_st
            begin
                wait (DataBus_AXI4Lite_tb_top.dut.state == st);
            end
            begin
                #50000;
                `uvm_error("EXT_RESET", $sformatf("timed out waiting for state %0d", st))
            end
        join_any
        disable wait_st;
        force DataBus_AXI4Lite_tb_top.rst_n = 1'b0;
        repeat (2) @(posedge DataBus_AXI4Lite_tb_top.clk);
        release DataBus_AXI4Lite_tb_top.rst_n;
        repeat (5) @(posedge DataBus_AXI4Lite_tb_top.clk);
        if (DataBus_AXI4Lite_tb_top.dut.state !== 3'd0)
            `uvm_error("EXT_RESET", $sformatf("state=%0d after reset from state %0d, expected IDLE", DataBus_AXI4Lite_tb_top.dut.state, st))
    endtask
endclass

`define DATABUS_EXT_TEST(TNAME, SEQT, RM, DM, EP, MD) \
class TNAME extends databus_ext_base_test; \
    `uvm_component_utils(TNAME) \
    function new(string name = `"TNAME`", uvm_component parent = null); \
        super.new(name, parent); \
    endfunction \
    task run_phase(uvm_phase phase); \
        SEQT rs; \
        watchdog_timeout = 5_000_000; \
        super.run_phase(phase); \
        rs = SEQT::type_id::create("rs"); \
        run_one(rs, RM, DM, EP, MD); \
        kill_watchdog(); \
        phase.drop_objection(this); \
    endtask \
endclass

`DATABUS_EXT_TEST(op_pair_matrix_test,     op_pair_matrix_seq,     0, 0, 0,  0)
`DATABUS_EXT_TEST(reserved_funct3_test,    reserved_funct3_seq,    0, 0, 0,  0)
`DATABUS_EXT_TEST(addr_walking_test,       addr_walking_seq,       0, 0, 0,  0)
`DATABUS_EXT_TEST(store_data_pattern_test, store_data_pattern_seq, 0, 0, 0,  0)
`DATABUS_EXT_TEST(error_all_sizes_test,    error_all_sizes_seq,    1, 0, 0,  0)
`DATABUS_EXT_TEST(latency_extremes_test,   latency_extremes_seq,   0, 1, 0,  0)
`DATABUS_EXT_TEST(load_extract_matrix_test, load_extract_matrix_seq, 0, 0, 0, 0)
`DATABUS_EXT_TEST(idle_quiet_test,         idle_quiet_seq,         0, 0, 0,  0)
`DATABUS_EXT_TEST(error_stress_test,       error_stress_seq,       2, 2, 25, 20)
`undef DATABUS_EXT_TEST

// Reset while parked in READ_DATA (BFM withholds RVALID for 500 cycles)
class reset_read_data_test extends databus_ext_base_test;
    `uvm_component_utils(reset_read_data_test)
    function new(string name = "reset_read_data_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        single_op_seq rs;
        axi_ext_seq   r_s;
        watchdog_timeout = 5_000_000;
        super.run_phase(phase);
        rs = single_op_seq::type_id::create("rs");
        rs.op_r = 1; rs.op_w = 0; rs.op_f = 3'b010; rs.op_a = 32'h100;
        r_s = axi_ext_seq::type_id::create("r_s");
        r_s.num_txns = 1; r_s.fixed_r = 500;
        fork
            r_s.start(env.vsqr.axi_r_sqr);
            rs.start(env.vsqr.req_sqr);
        join_none
        reset_from_state(3'd2);
        disable fork;
        #100;
        kill_watchdog();
        phase.drop_objection(this);
    endtask
endclass

// Reset while parked in WRITE_RESP (BFM withholds BVALID for 500 cycles)
class reset_write_resp_test extends databus_ext_base_test;
    `uvm_component_utils(reset_write_resp_test)
    function new(string name = "reset_write_resp_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        single_op_seq rs;
        axi_ext_seq   w_s;
        watchdog_timeout = 5_000_000;
        super.run_phase(phase);
        rs = single_op_seq::type_id::create("rs");
        rs.op_r = 0; rs.op_w = 1; rs.op_f = 3'b010; rs.op_a = 32'h100;
        w_s = axi_ext_seq::type_id::create("w_s");
        w_s.num_txns = 1; w_s.fixed_b = 500;
        fork
            w_s.start(env.vsqr.axi_w_sqr);
            rs.start(env.vsqr.req_sqr);
        join_none
        reset_from_state(3'd4);
        disable fork;
        #100;
        kill_watchdog();
        phase.drop_objection(this);
    endtask
endclass

// Reset on the cycle the FSM is in FAULT (misaligned store)
class reset_fault_test extends databus_ext_base_test;
    `uvm_component_utils(reset_fault_test)
    function new(string name = "reset_fault_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        single_op_seq rs;
        watchdog_timeout = 5_000_000;
        super.run_phase(phase);
        rs = single_op_seq::type_id::create("rs");
        rs.op_r = 0; rs.op_w = 1; rs.op_f = 3'b010; rs.op_a = 32'h102;
        fork
            rs.start(env.vsqr.req_sqr);
        join_none
        reset_from_state(3'd5);
        disable fork;
        #100;
        kill_watchdog();
        phase.drop_objection(this);
    endtask
endclass

// Non-reset added tests chained in one simulation
class databus_extended_test extends databus_ext_base_test;
    `uvm_component_utils(databus_extended_test)
    function new(string name = "databus_extended_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        op_pair_matrix_seq      s1;
        reserved_funct3_seq     s2;
        addr_walking_seq        s3;
        store_data_pattern_seq  s4;
        error_all_sizes_seq     s5;
        latency_extremes_seq    s6;
        load_extract_matrix_seq s7;
        idle_quiet_seq          s8;
        error_stress_seq        s9;
        watchdog_timeout = 20_000_000;
        super.run_phase(phase);
        s1 = op_pair_matrix_seq::type_id::create("s1");      run_one(s1, 0, 0, 0, 0);
        s2 = reserved_funct3_seq::type_id::create("s2");     run_one(s2, 0, 0, 0, 0);
        s3 = addr_walking_seq::type_id::create("s3");        run_one(s3, 0, 0, 0, 0);
        s4 = store_data_pattern_seq::type_id::create("s4");  run_one(s4, 0, 0, 0, 0);
        s5 = error_all_sizes_seq::type_id::create("s5");     run_one(s5, 1, 0, 0, 0);
        s6 = latency_extremes_seq::type_id::create("s6");    run_one(s6, 0, 1, 0, 0);
        s7 = load_extract_matrix_seq::type_id::create("s7"); run_one(s7, 0, 0, 0, 0);
        s8 = idle_quiet_seq::type_id::create("s8");          run_one(s8, 0, 0, 0, 0);
        s9 = error_stress_seq::type_id::create("s9");        run_one(s9, 2, 2, 25, 20);
        kill_watchdog();
        phase.drop_objection(this);
    endtask
endclass
