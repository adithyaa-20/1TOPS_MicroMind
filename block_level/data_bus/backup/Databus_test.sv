`ifndef DATABUS_AXI4LITE_TEST_SV
`define DATABUS_AXI4LITE_TEST_SV

class databus_base_test extends uvm_test;

    `uvm_component_utils(databus_base_test)

    databus_env env;
    bit expect_watchdog_timeout = 0; // set to 1 in TC_ILL_04/05-style tests

    function new(string name = "databus_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = databus_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
        uvm_top.set_timeout(510000, 0); // kept above the 500000 local watchdog so the local one always wins the race
    endfunction

    virtual task run_phase(uvm_phase phase);
        // per-test watchdog; TC_ILL_04/05 rely on this firing instead of
        // the AXI side ever completing a handshake
        phase.raise_objection(this);
        fork
            begin
                #500000; // 500us
                if (expect_watchdog_timeout) begin
                    `uvm_info("WATCHDOG", "expected deadlock reached, watchdog fired as designed", UVM_LOW)
                end else begin
                    `uvm_error("WATCHDOG", "test exceeded maximum runtime")
                end
                phase.drop_objection(this);
            end
        join_none
    endtask

endclass

//=================================================================
// Sanity
//=================================================================
class sanity_test extends databus_base_test;
    `uvm_component_utils(sanity_test)
    function new(string name = "sanity_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        vseq_directed_with_default_axi vseq;
        super.run_phase(phase);
        vseq = vseq_directed_with_default_axi::type_id::create("vseq");
        vseq.req_seq = sanity_load_store_seq::type_id::create("req_seq");
        vseq.start(env.vsqr);
        #100;
        phase.drop_objection(this);
    endtask
endclass

//=================================================================
// Directed tests (TC_DIR_xx) - req-side directed sequence run
// against the default zero-latency/always-OKAY AXI responder,
// except where the scenario itself is AXI-side (resp/order).
//=================================================================
`define DATABUS_DIRECTED_TEST(TEST_NAME, REQ_SEQ_TYPE) \
class TEST_NAME extends databus_base_test; \
    `uvm_component_utils(TEST_NAME) \
    function new(string name = `"TEST_NAME`", uvm_component parent = null); \
        super.new(name, parent); \
    endfunction \
    task run_phase(uvm_phase phase); \
        vseq_directed_with_default_axi vseq; \
        super.run_phase(phase); \
        vseq = vseq_directed_with_default_axi::type_id::create("vseq"); \
        vseq.req_seq = REQ_SEQ_TYPE::type_id::create("req_seq"); \
        vseq.start(env.vsqr); \
        #100; \
        phase.drop_objection(this); \
    endtask \
endclass

`DATABUS_DIRECTED_TEST(word_load_test,             word_load_seq)
`DATABUS_DIRECTED_TEST(byte_load_test,              byte_load_seq)
`DATABUS_DIRECTED_TEST(half_load_test,              half_load_seq)
`DATABUS_DIRECTED_TEST(byte_store_test,             byte_store_seq)
`DATABUS_DIRECTED_TEST(half_store_test,             half_store_seq)
`DATABUS_DIRECTED_TEST(word_store_test,             word_store_seq)
`DATABUS_DIRECTED_TEST(misaligned_half_load_test,   misaligned_half_load_seq)
`DATABUS_DIRECTED_TEST(misaligned_word_store_test,  misaligned_word_store_seq)
`DATABUS_DIRECTED_TEST(simultaneous_rw_test,        simultaneous_rw_seq)
`DATABUS_DIRECTED_TEST(half_addr_boundary_test,     half_addr_boundary_seq)
`DATABUS_DIRECTED_TEST(word_addr_offsets_test,      word_addr_offsets_seq)
`DATABUS_DIRECTED_TEST(back_to_back_ls_test,        back_to_back_ls_seq)

// TC_DIR_05 : read_error_slverr - word load against an SLVERR responder
class read_error_test extends databus_base_test;
    `uvm_component_utils(read_error_test)
    function new(string name = "read_error_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        word_load_seq       req_seq;
        axi_read_error_seq  axi_seq;
        super.run_phase(phase);
        req_seq = word_load_seq::type_id::create("req_seq");
        axi_seq = axi_read_error_seq::type_id::create("axi_seq");
        fork
            axi_seq.start(env.vsqr.axi_sqr);
            req_seq.start(env.vsqr.req_sqr);
        join_any
        #100;
        phase.drop_objection(this);
    endtask
endclass

// TC_DIR_11 : write_error_decerr
class write_error_test extends databus_base_test;
    `uvm_component_utils(write_error_test)
    function new(string name = "write_error_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        word_store_seq       req_seq;
        axi_write_error_seq  axi_seq;
        super.run_phase(phase);
        req_seq = word_store_seq::type_id::create("req_seq");
        axi_seq = axi_write_error_seq::type_id::create("axi_seq");
        fork
            axi_seq.start(env.vsqr.axi_sqr);
            req_seq.start(env.vsqr.req_sqr);
        join_any
        #100;
        phase.drop_objection(this);
    endtask
endclass

// TC_DIR_09 / TC_DIR_10 / TC_CORN_05 : write handshake ordering
`define DATABUS_WRITE_ORDER_TEST(TEST_NAME, AXI_SEQ_TYPE) \
class TEST_NAME extends databus_base_test; \
    `uvm_component_utils(TEST_NAME) \
    function new(string name = `"TEST_NAME`", uvm_component parent = null); \
        super.new(name, parent); \
    endfunction \
    task run_phase(uvm_phase phase); \
        word_store_seq req_seq; \
        AXI_SEQ_TYPE   axi_seq; \
        super.run_phase(phase); \
        req_seq = word_store_seq::type_id::create("req_seq"); \
        axi_seq = AXI_SEQ_TYPE::type_id::create("axi_seq"); \
        fork \
            axi_seq.start(env.vsqr.axi_sqr); \
            req_seq.start(env.vsqr.req_sqr); \
        join_any \
        #100; \
        phase.drop_objection(this); \
    endtask \
endclass

`DATABUS_WRITE_ORDER_TEST(aw_before_w_test, axi_aw_before_w_seq)
`DATABUS_WRITE_ORDER_TEST(w_before_aw_test, axi_w_before_aw_seq)
`DATABUS_WRITE_ORDER_TEST(aw_w_same_cycle_test, axi_same_cycle_seq)

//=================================================================
// Corner tests (TC_CORN_xx)
//=================================================================
class corner_addr_load_test extends databus_base_test;
    `uvm_component_utils(corner_addr_load_test)
    function new(string name = "corner_addr_load_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        vseq_directed_with_default_axi vseq;
        corner_addr_seq req_seq;
        super.run_phase(phase);
        req_seq = corner_addr_seq::type_id::create("req_seq");
        req_seq.is_store = 0;
        vseq = vseq_directed_with_default_axi::type_id::create("vseq");
        vseq.req_seq = req_seq;
        vseq.start(env.vsqr);
        #100;
        phase.drop_objection(this);
    endtask
endclass

class corner_addr_store_test extends databus_base_test;
    `uvm_component_utils(corner_addr_store_test)
    function new(string name = "corner_addr_store_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        vseq_directed_with_default_axi vseq;
        corner_addr_seq req_seq;
        super.run_phase(phase);
        req_seq = corner_addr_seq::type_id::create("req_seq");
        req_seq.is_store = 1;
        vseq = vseq_directed_with_default_axi::type_id::create("vseq");
        vseq.req_seq = req_seq;
        vseq.start(env.vsqr);
        #100;
        phase.drop_objection(this);
    endtask
endclass

//=================================================================
// Illegal / hang scenarios (TC_ILL_xx)
//=================================================================
class exokay_resp_test extends databus_base_test;
    `uvm_component_utils(exokay_resp_test)
    function new(string name = "exokay_resp_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        random_req_seq  req_seq;
        axi_exokay_seq  axi_seq;
        super.run_phase(phase);
        req_seq = random_req_seq::type_id::create("req_seq");
        req_seq.num_txns = 10;
        axi_seq = axi_exokay_seq::type_id::create("axi_seq");
        fork
            axi_seq.start(env.vsqr.axi_sqr);
            req_seq.start(env.vsqr.req_sqr);
        join_any
        #100;
        phase.drop_objection(this);
    endtask
endclass

// TC_ILL_04 : arvalid_never_acked - expects the run_phase watchdog to fire
class ar_never_acked_test extends databus_base_test;
    `uvm_component_utils(ar_never_acked_test)
    function new(string name = "ar_never_acked_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        word_load_seq            req_seq;
        axi_never_ar_ready_seq   axi_seq;
        super.run_phase(phase);
        expect_watchdog_timeout = 1;
        req_seq = word_load_seq::type_id::create("req_seq");
        axi_seq = axi_never_ar_ready_seq::type_id::create("axi_seq");
        fork
            axi_seq.start(env.vsqr.axi_sqr);
            req_seq.start(env.vsqr.req_sqr);
        join_any
        // intentionally do not drop the objection promptly: the DUT is
        // expected to remain parked in READ_ADDR until the watchdog fires
    endtask
endclass

// TC_ILL_05 : w_never_acked
class w_never_acked_test extends databus_base_test;
    `uvm_component_utils(w_never_acked_test)
    function new(string name = "w_never_acked_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        word_store_seq          req_seq;
        axi_never_w_ready_seq   axi_seq;
        super.run_phase(phase);
        expect_watchdog_timeout = 1;
        req_seq = word_store_seq::type_id::create("req_seq");
        axi_seq = axi_never_w_ready_seq::type_id::create("axi_seq");
        fork
            axi_seq.start(env.vsqr.axi_sqr);
            req_seq.start(env.vsqr.req_sqr);
        join_any
    endtask
endclass

//=================================================================
// Random / constrained-random / stress (TC_RAND_xx, TC_CRAND_xx, TC_STR_xx)
//=================================================================
class random_test extends databus_base_test;
    `uvm_component_utils(random_test)
    function new(string name = "random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        vseq_random vseq;
        super.run_phase(phase);
        vseq = vseq_random::type_id::create("vseq");
        vseq.num_txns = 500;
        vseq.start(env.vsqr);
        #200;
        phase.drop_objection(this);
    endtask
endclass

class constrained_random_test extends databus_base_test;
    `uvm_component_utils(constrained_random_test)
    function new(string name = "constrained_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        vseq_constrained_random vseq;
        super.run_phase(phase);
        vseq = vseq_constrained_random::type_id::create("vseq");
        vseq.num_txns = 300;
        vseq.start(env.vsqr);
        #200;
        phase.drop_objection(this);
    endtask
endclass

class stress_test extends databus_base_test;
    `uvm_component_utils(stress_test)
    function new(string name = "stress_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        vseq_stress_mixed vseq;
        super.run_phase(phase);
        vseq = vseq_stress_mixed::type_id::create("vseq");
        vseq.start(env.vsqr);
        #200;
        phase.drop_objection(this);
    endtask
endclass

// TC_ID_xx / TC_STAGE_xx-style full regression entry point : runs the
// weighted constrained-random stream for a large transaction count,
// intended for the nightly/coverage-closure run.
class databus_regression_test extends databus_base_test;
    `uvm_component_utils(databus_regression_test)
    function new(string name = "databus_regression_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        vseq_constrained_random vseq;
        super.run_phase(phase);
        vseq = vseq_constrained_random::type_id::create("vseq");
        vseq.num_txns = 2000;
        vseq.start(env.vsqr);
        #500;
        phase.drop_objection(this);
    endtask
endclass

`endif
