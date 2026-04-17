`ifndef IFIDREGISTER_TEST_SV
`define IFIDREGISTER_TEST_SV

// ============================================================
// FILE    : IfIdRegister_test.sv
// DUT     : IfIdRegister
// PURPOSE : All UVM test classes.
//           IfIdRegister_base_test  — creates env, topology dump
//           IfIdRegister_<tc>_test  — one per test case
//           IfIdRegister_regression_test — runs all in plan order
//
// Run a single test:
//   +UVM_TESTNAME=IfIdRegister_sanity_test
//   +UVM_TESTNAME=IfIdRegister_tc116_test    (stall test)
//   +UVM_TESTNAME=IfIdRegister_regression_test
// ============================================================

// ============================================================
// BASE TEST
// ============================================================
class IfIdRegister_base_test extends uvm_test;

    `uvm_component_utils(IfIdRegister_base_test)

    IfIdRegister_env env;

    function new(string name = "IfIdRegister_base_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = IfIdRegister_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        `uvm_info("IFID_TEST","UVM Topology:", UVM_LOW)
        uvm_top.print_topology();
    endfunction

    virtual task run_phase(uvm_phase phase);
        `uvm_fatal("IFID_TEST","run_phase must be overridden")
    endtask

    function void report_phase(uvm_phase phase);
        uvm_report_server svr = uvm_report_server::get_server();
        int err   = svr.get_severity_count(UVM_ERROR);
        int fatal = svr.get_severity_count(UVM_FATAL);
        `uvm_info("IFID_TEST", $sformatf(
            "\n╔══════════════════════════════════════════╗\
             \n║  TEST RESULT : %-26s  ║\
             \n║  Test  : %-32s  ║\
             \n║  Errors: %-5d  Fatals: %-5d             ║\
             \n╚══════════════════════════════════════════╝",
            (err==0 && fatal==0) ? "PASSED" : "FAILED",
            get_full_name(), err, fatal
        ), UVM_LOW)
    endfunction

endclass : IfIdRegister_base_test


// ─────────────────────────────────────────────────────────────
// Macro — one test class per sequence, minimal boilerplate
// ─────────────────────────────────────────────────────────────
`define IFID_TEST(TC_CLASS, SEQ_CLASS)                          \
class TC_CLASS extends IfIdRegister_base_test;                  \
    `uvm_component_utils(TC_CLASS)                              \
    function new(string name=`"TC_CLASS`",                      \
                 uvm_component parent=null);                    \
        super.new(name,parent);                                 \
    endfunction                                                 \
    task run_phase(uvm_phase phase);                            \
        SEQ_CLASS seq;                                          \
        seq = SEQ_CLASS::type_id::create("seq");                \
        phase.raise_objection(this, `"TC_CLASS`");              \
        seq.start(env.agt.sqr);                                 \
        phase.drop_objection(this, `"TC_CLASS done`");          \
    endtask                                                     \
endclass

// ── Sanity ────────────────────────────────────────────────────
`IFID_TEST(IfIdRegister_sanity_test,  IfIdRegister_sanity_seq)

// ── Directed TC-101 .. TC-120 ─────────────────────────────────
`IFID_TEST(IfIdRegister_tc101_test,  IfIdRegister_tc101_seq)
`IFID_TEST(IfIdRegister_tc102_test,  IfIdRegister_tc102_seq)
`IFID_TEST(IfIdRegister_tc103_test,  IfIdRegister_tc103_seq)
`IFID_TEST(IfIdRegister_tc104_test,  IfIdRegister_tc104_seq)
`IFID_TEST(IfIdRegister_tc105_test,  IfIdRegister_tc105_seq)
`IFID_TEST(IfIdRegister_tc106_test,  IfIdRegister_tc106_seq)
`IFID_TEST(IfIdRegister_tc107_test,  IfIdRegister_tc107_seq)
`IFID_TEST(IfIdRegister_tc108_test,  IfIdRegister_tc108_seq)
`IFID_TEST(IfIdRegister_tc109_test,  IfIdRegister_tc109_seq)
`IFID_TEST(IfIdRegister_tc110_test,  IfIdRegister_tc110_seq)
`IFID_TEST(IfIdRegister_tc111_test,  IfIdRegister_tc111_seq)
`IFID_TEST(IfIdRegister_tc112_test,  IfIdRegister_tc112_seq)
`IFID_TEST(IfIdRegister_tc113_test,  IfIdRegister_tc113_seq)
`IFID_TEST(IfIdRegister_tc114_test,  IfIdRegister_tc114_seq)
`IFID_TEST(IfIdRegister_tc115_test,  IfIdRegister_tc115_seq)
`IFID_TEST(IfIdRegister_tc116_test,  IfIdRegister_tc116_seq)
`IFID_TEST(IfIdRegister_tc117_test,  IfIdRegister_tc117_seq)
`IFID_TEST(IfIdRegister_tc118_test,  IfIdRegister_tc118_seq)
`IFID_TEST(IfIdRegister_tc119_test,  IfIdRegister_tc119_seq)
`IFID_TEST(IfIdRegister_tc120_test,  IfIdRegister_tc120_seq)

// ── Random TC-201..202 ────────────────────────────────────────
`IFID_TEST(IfIdRegister_tc201_test,  IfIdRegister_tc201_seq)
`IFID_TEST(IfIdRegister_tc202_test,  IfIdRegister_tc202_seq)

// ── Constrained TC-301..305 ───────────────────────────────────
`IFID_TEST(IfIdRegister_tc301_test,  IfIdRegister_tc301_seq)
`IFID_TEST(IfIdRegister_tc302_test,  IfIdRegister_tc302_seq)
`IFID_TEST(IfIdRegister_tc303_test,  IfIdRegister_tc303_seq)
`IFID_TEST(IfIdRegister_tc304_test,  IfIdRegister_tc304_seq)
`IFID_TEST(IfIdRegister_tc305_test,  IfIdRegister_tc305_seq)

// ── Corner TC-401..408 ────────────────────────────────────────
`IFID_TEST(IfIdRegister_tc401_test,  IfIdRegister_tc401_seq)
`IFID_TEST(IfIdRegister_tc402_test,  IfIdRegister_tc402_seq)
`IFID_TEST(IfIdRegister_tc403_test,  IfIdRegister_tc403_seq)
`IFID_TEST(IfIdRegister_tc404_test,  IfIdRegister_tc404_seq)
`IFID_TEST(IfIdRegister_tc405_test,  IfIdRegister_tc405_seq)
`IFID_TEST(IfIdRegister_tc406_test,  IfIdRegister_tc406_seq)
`IFID_TEST(IfIdRegister_tc407_test,  IfIdRegister_tc407_seq)
`IFID_TEST(IfIdRegister_tc408_test,  IfIdRegister_tc408_seq)

//--TC-404b-------------------------------------------------------
`IFID_TEST(IfIdRegister_tc404b_test, IfIdRegister_tc404b_seq)

// ── Error TC-501..504 ─────────────────────────────────────────
`IFID_TEST(IfIdRegister_tc501_test,  IfIdRegister_tc501_seq)
`IFID_TEST(IfIdRegister_tc502_test,  IfIdRegister_tc502_seq)
`IFID_TEST(IfIdRegister_tc503_test,  IfIdRegister_tc503_seq)
`IFID_TEST(IfIdRegister_tc504_test,  IfIdRegister_tc504_seq)

// ── Stress TC-601..603 ────────────────────────────────────────
`IFID_TEST(IfIdRegister_tc601_test,  IfIdRegister_tc601_seq)
`IFID_TEST(IfIdRegister_tc602_test,  IfIdRegister_tc602_seq)
`IFID_TEST(IfIdRegister_tc603_test,  IfIdRegister_tc603_seq)

//--TC-701...704--------------------------------------------------
`IFID_TEST(IfIdRegister_tc701_test, IfIdRegister_tc701_seq)
`IFID_TEST(IfIdRegister_tc702_test, IfIdRegister_tc702_seq)
`IFID_TEST(IfIdRegister_tc703_test, IfIdRegister_tc703_seq)
`IFID_TEST(IfIdRegister_tc704_test, IfIdRegister_tc704_seq)
`IFID_TEST(IfIdRegister_tc705_test, IfIdRegister_tc705_seq)

// ============================================================
// FULL REGRESSION TEST
// ============================================================
class IfIdRegister_regression_test extends IfIdRegister_base_test;

    `uvm_component_utils(IfIdRegister_regression_test)

    function new(string name = "IfIdRegister_regression_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this, "Regression");
        `uvm_info("IFID_TEST","===== REGRESSION START =====",UVM_LOW)

        run_seq(IfIdRegister_sanity_seq::type_id::create("s001"));

        run_seq(IfIdRegister_tc101_seq::type_id::create("s101"));
        run_seq(IfIdRegister_tc102_seq::type_id::create("s102"));
        run_seq(IfIdRegister_tc103_seq::type_id::create("s103"));
        run_seq(IfIdRegister_tc104_seq::type_id::create("s104"));
        run_seq(IfIdRegister_tc105_seq::type_id::create("s105"));
        run_seq(IfIdRegister_tc106_seq::type_id::create("s106"));
        run_seq(IfIdRegister_tc107_seq::type_id::create("s107"));
        run_seq(IfIdRegister_tc108_seq::type_id::create("s108"));
        run_seq(IfIdRegister_tc109_seq::type_id::create("s109"));
        run_seq(IfIdRegister_tc110_seq::type_id::create("s110"));
        run_seq(IfIdRegister_tc111_seq::type_id::create("s111"));
        run_seq(IfIdRegister_tc112_seq::type_id::create("s112"));
        run_seq(IfIdRegister_tc113_seq::type_id::create("s113"));
        run_seq(IfIdRegister_tc114_seq::type_id::create("s114"));
        run_seq(IfIdRegister_tc115_seq::type_id::create("s115"));
        run_seq(IfIdRegister_tc116_seq::type_id::create("s116"));
        run_seq(IfIdRegister_tc117_seq::type_id::create("s117"));
        run_seq(IfIdRegister_tc118_seq::type_id::create("s118"));
        run_seq(IfIdRegister_tc119_seq::type_id::create("s119"));
        run_seq(IfIdRegister_tc120_seq::type_id::create("s120"));

        run_seq(IfIdRegister_tc201_seq::type_id::create("s201"));
        run_seq(IfIdRegister_tc202_seq::type_id::create("s202"));

        run_seq(IfIdRegister_tc301_seq::type_id::create("s301"));
        run_seq(IfIdRegister_tc302_seq::type_id::create("s302"));
        run_seq(IfIdRegister_tc303_seq::type_id::create("s303"));
        run_seq(IfIdRegister_tc304_seq::type_id::create("s304"));
        run_seq(IfIdRegister_tc305_seq::type_id::create("s305"));

        run_seq(IfIdRegister_tc401_seq::type_id::create("s401"));
        run_seq(IfIdRegister_tc402_seq::type_id::create("s402"));
        run_seq(IfIdRegister_tc403_seq::type_id::create("s403"));
        run_seq(IfIdRegister_tc404_seq::type_id::create("s404"));
        run_seq(IfIdRegister_tc405_seq::type_id::create("s405"));
        run_seq(IfIdRegister_tc406_seq::type_id::create("s406"));
        run_seq(IfIdRegister_tc407_seq::type_id::create("s407"));
        run_seq(IfIdRegister_tc408_seq::type_id::create("s408"));
        run_seq(IfIdRegister_tc404b_seq::type_id::create("s404b"));
        
	run_seq(IfIdRegister_tc501_seq::type_id::create("s501"));
        run_seq(IfIdRegister_tc502_seq::type_id::create("s502"));
        run_seq(IfIdRegister_tc503_seq::type_id::create("s503"));
        run_seq(IfIdRegister_tc504_seq::type_id::create("s504"));

        run_seq(IfIdRegister_tc601_seq::type_id::create("s601"));
        run_seq(IfIdRegister_tc602_seq::type_id::create("s602"));
        run_seq(IfIdRegister_tc603_seq::type_id::create("s603"));

	run_seq(IfIdRegister_tc701_seq::type_id::create("s701"));
        run_seq(IfIdRegister_tc702_seq::type_id::create("s702"));
        run_seq(IfIdRegister_tc703_seq::type_id::create("s703"));
        run_seq(IfIdRegister_tc704_seq::type_id::create("s704"));
        run_seq(IfIdRegister_tc705_seq::type_id::create("s705"));
        
	`uvm_info("IFID_TEST","===== REGRESSION COMPLETE =====",UVM_LOW)
        phase.drop_objection(this, "Regression done");
    endtask

    task run_seq(uvm_sequence_base seq);
        `uvm_info("IFID_TEST",
            $sformatf("Starting: %s", seq.get_name()), UVM_LOW)
        seq.start(env.agt.sqr);
        `uvm_info("IFID_TEST",
            $sformatf("Finished: %s", seq.get_name()), UVM_LOW)
    endtask

endclass : IfIdRegister_regression_test

`endif // IFIDREGISTER_TEST_SV
