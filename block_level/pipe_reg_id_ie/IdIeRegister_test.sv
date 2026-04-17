`ifndef IDIEREGSITER_TEST_SV
`define IDIEREGSITER_TEST_SV

class IdIeRegister_base_test extends uvm_test;

    `uvm_component_utils(IdIeRegister_base_test)

    IdIeRegister_env env;

    function new(string name = "IdIeRegister_base_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = IdIeRegister_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        `uvm_info("IDIE_TEST", "UVM Topology:", UVM_LOW)
        uvm_top.print_topology();
    endfunction

    virtual task run_phase(uvm_phase phase);
        `uvm_fatal("IDIE_TEST", "run_phase must be overridden")
    endtask

    function void report_phase(uvm_phase phase);
        uvm_report_server svr = uvm_report_server::get_server();
        int err   = svr.get_severity_count(UVM_ERROR);
        int fatal = svr.get_severity_count(UVM_FATAL);
        `uvm_info("IDIE_TEST", $sformatf(
            "\nTEST RESULT : %s\nTest : %s\nErrors: %0d Fatals: %0d",
            (err==0 && fatal==0) ? "PASSED" : "FAILED",
            get_full_name(), err, fatal
        ), UVM_LOW)
    endfunction

endclass


`define IDIE_TEST(TC_CLASS, SEQ_CLASS)                          \
class TC_CLASS extends IdIeRegister_base_test;                  \
    `uvm_component_utils(TC_CLASS)                              \
    function new(string name=`"TC_CLASS`",                      \
                 uvm_component parent=null);                    \
        super.new(name,parent);                                 \
    endfunction                                                 \
    task run_phase(uvm_phase phase);                            \
        SEQ_CLASS seq;                                          \
        seq = SEQ_CLASS::type_id::create("seq");                \
        phase.raise_objection(this);                            \
        seq.start(env.agt.sqr);                                 \
        phase.drop_objection(this);                             \
    endtask                                                     \
endclass


// ================= REGRESSION TEST =================
class IdIeRegister_regression_test extends IdIeRegister_base_test;

    `uvm_component_utils(IdIeRegister_regression_test)

    function new(string name = "IdIeRegister_regression_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        `uvm_info("IDIE_TEST","===== REGRESSION START =====",UVM_LOW)

        // Run all sequences
        run_seq(IdIeRegister_sanity_seq::type_id::create("s001"));
        run_seq(IdIeRegister_tc101_seq::type_id::create("s101"));
        run_seq(IdIeRegister_tc102_seq::type_id::create("s102"));
        run_seq(IdIeRegister_tc103_seq::type_id::create("s103"));
        run_seq(IdIeRegister_tc104_seq::type_id::create("s104"));
        run_seq(IdIeRegister_tc105_seq::type_id::create("s105"));
        run_seq(IdIeRegister_tc201_seq::type_id::create("s201"));
        run_seq(IdIeRegister_tc202_seq::type_id::create("s202"));
        run_seq(IdIeRegister_tc303_seq::type_id::create("s303"));
        run_seq(IdIeRegister_tc601_seq::type_id::create("s601"));

        // ================= COVERAGE BOOST (FIXED) =================
        `uvm_info("IDIE_TEST","Running coverage boost",UVM_LOW)

        repeat (20) begin
            run_seq(IdIeRegister_tc201_seq::type_id::create("cov_norm"));
            run_seq(IdIeRegister_tc202_seq::type_id::create("cov_flush"));
            run_seq(IdIeRegister_tc303_seq::type_id::create("cov_mix"));
        end

        `uvm_info("IDIE_TEST","===== REGRESSION COMPLETE =====",UVM_LOW)

        phase.drop_objection(this);
    endtask

    task run_seq(uvm_sequence_base seq);
        seq.start(env.agt.sqr);
    endtask

endclass

`endif IDIEREGISTER_TEST_SV
