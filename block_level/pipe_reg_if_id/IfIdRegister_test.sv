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

        uvm_top.set_timeout(500_000_000, 1);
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

// ── Bubble PC-hold TC-121 .. TC-131 (TC-121 had no test class) ─
`IFID_TEST(IfIdRegister_tc121_test,  IfIdRegister_tc121_seq)
`IFID_TEST(IfIdRegister_tc122_test,  IfIdRegister_tc122_seq)
`IFID_TEST(IfIdRegister_tc123_test,  IfIdRegister_tc123_seq)
`IFID_TEST(IfIdRegister_tc124_test,  IfIdRegister_tc124_seq)
`IFID_TEST(IfIdRegister_tc125_test,  IfIdRegister_tc125_seq)
`IFID_TEST(IfIdRegister_tc126_test,  IfIdRegister_tc126_seq)
`IFID_TEST(IfIdRegister_tc127_test,  IfIdRegister_tc127_seq)
`IFID_TEST(IfIdRegister_tc128_test,  IfIdRegister_tc128_seq)
`IFID_TEST(IfIdRegister_tc129_test,  IfIdRegister_tc129_seq)
`IFID_TEST(IfIdRegister_tc130_test,  IfIdRegister_tc130_seq)
`IFID_TEST(IfIdRegister_tc131_test,  IfIdRegister_tc131_seq)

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

// ── NEW: Coverage closure TC-801..810 ─────────────────────────
`IFID_TEST(IfIdRegister_tc801_test,   IfIdRegister_tc801_seq)  // flush wins over stall (branch)
`IFID_TEST(IfIdRegister_tc802_test,   IfIdRegister_tc802_seq)  // MC/DC condition pairs
`IFID_TEST(IfIdRegister_tc803_test,   IfIdRegister_tc803_seq)  // every RTL line group
`IFID_TEST(IfIdRegister_tc804_test,   IfIdRegister_tc804_seq)  // full branch walk
`IFID_TEST(IfIdRegister_tc805_test,   IfIdRegister_tc805_seq)  // buffer_empty in all modes
`IFID_TEST(IfIdRegister_tc806_test,   IfIdRegister_tc806_seq)  // long stall → flush jump
`IFID_TEST(IfIdRegister_tc807_test,   IfIdRegister_tc807_seq)  // async reset line coverage
`IFID_TEST(IfIdRegister_tc808_test,   IfIdRegister_tc808_seq)  // all 8 control combos x50
`IFID_TEST(IfIdRegister_tc809_test,   IfIdRegister_tc809_seq)  // stall-hold walking-one
`IFID_TEST(IfIdRegister_tc810_test,   IfIdRegister_tc810_seq)  // final catch-all sweep

//-----TC901---TC903-------------------------------------------
`IFID_TEST(IfIdRegister_tc901_test, IfIdRegister_tc901_seq)
`IFID_TEST(IfIdRegister_tc902_test, IfIdRegister_tc902_seq)
`IFID_TEST(IfIdRegister_tc903_test, IfIdRegister_tc903_seq)

// ── Coverage closure TC-1001..1005 ───────────────────────────
`IFID_TEST(IfIdRegister_tc1001_test, IfIdRegister_tc1001_seq)
`IFID_TEST(IfIdRegister_tc1002_test, IfIdRegister_tc1002_seq)
`IFID_TEST(IfIdRegister_tc1003_test, IfIdRegister_tc1003_seq)
`IFID_TEST(IfIdRegister_tc1004_test, IfIdRegister_tc1004_seq)
`IFID_TEST(IfIdRegister_tc1005_test, IfIdRegister_tc1005_seq)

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
        run_seq(IfIdRegister_tc121_seq::type_id::create("s121"));   // bubble PC-hold (was missing)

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
       // AFTER — replace with:
        run_seq(IfIdRegister_tc404b_seq::type_id::create("s404b_1"));
        run_seq(IfIdRegister_tc404b_seq::type_id::create("s404b_2"));  // COV_A15 needs more hits
        run_seq(IfIdRegister_tc404b_seq::type_id::create("s404b_3"));
        run_seq(IfIdRegister_tc404b_seq::type_id::create("s404b_4"));
        run_seq(IfIdRegister_tc404b_seq::type_id::create("s404b_5"));

        run_seq(IfIdRegister_tc501_seq::type_id::create("s501"));
        run_seq(IfIdRegister_tc502_seq::type_id::create("s502"));
        run_seq(IfIdRegister_tc503_seq::type_id::create("s503"));
        run_seq(IfIdRegister_tc504_seq::type_id::create("s504"));

        run_seq(IfIdRegister_tc601_seq::type_id::create("s601"));
        run_seq(IfIdRegister_tc602_seq::type_id::create("s602"));
        run_seq(IfIdRegister_tc603_seq::type_id::create("s603"));

        // AFTER — run each multiple times to accumulate hits:
        // TC-701: all 4 branches — run 3x for line/branch coverage
        run_seq(IfIdRegister_tc701_seq::type_id::create("s701a"));
        run_seq(IfIdRegister_tc701_seq::type_id::create("s701b"));
        run_seq(IfIdRegister_tc701_seq::type_id::create("s701c"));

        // TC-702: flush+stall simultaneously — run 3x
        run_seq(IfIdRegister_tc702_seq::type_id::create("s702a"));
        run_seq(IfIdRegister_tc702_seq::type_id::create("s702b"));
        run_seq(IfIdRegister_tc702_seq::type_id::create("s702c"));

        // TC-703: buffer_empty transitions
        run_seq(IfIdRegister_tc703_seq::type_id::create("s703a"));
        run_seq(IfIdRegister_tc703_seq::type_id::create("s703b"));

        // TC-704: state machine walk — run 3x for condition coverage
        run_seq(IfIdRegister_tc704_seq::type_id::create("s704a"));
        run_seq(IfIdRegister_tc704_seq::type_id::create("s704b"));
        run_seq(IfIdRegister_tc704_seq::type_id::create("s704c"));

        // TC-705: exhaustive condition matrix — most important, run 5x
        run_seq(IfIdRegister_tc705_seq::type_id::create("s705a"));
        run_seq(IfIdRegister_tc705_seq::type_id::create("s705b"));
        run_seq(IfIdRegister_tc705_seq::type_id::create("s705c"));
        run_seq(IfIdRegister_tc705_seq::type_id::create("s705d"));
        run_seq(IfIdRegister_tc705_seq::type_id::create("s705e"));

        // TC-504: rst_n bounce — adds more COV_A01 negedge attempts
        run_seq(IfIdRegister_tc504_seq::type_id::create("s504b"));
        run_seq(IfIdRegister_tc504_seq::type_id::create("s504c"));
        run_seq(IfIdRegister_tc504_seq::type_id::create("s504d"));
 // TC-801: flush=1 AND stall=1 simultaneously — the #1 gap
        run_seq(IfIdRegister_tc801_seq::type_id::create("s801a"));
        run_seq(IfIdRegister_tc801_seq::type_id::create("s801b"));
        run_seq(IfIdRegister_tc801_seq::type_id::create("s801c"));

        // TC-802: MC/DC condition pairs — closes COND coverage
        run_seq(IfIdRegister_tc802_seq::type_id::create("s802a"));
        run_seq(IfIdRegister_tc802_seq::type_id::create("s802b"));
        run_seq(IfIdRegister_tc802_seq::type_id::create("s802c"));
        run_seq(IfIdRegister_tc802_seq::type_id::create("s802d"));
        run_seq(IfIdRegister_tc802_seq::type_id::create("s802e"));

        // TC-803: all RTL line groups exercised — closes LINE coverage
        run_seq(IfIdRegister_tc803_seq::type_id::create("s803a"));
        run_seq(IfIdRegister_tc803_seq::type_id::create("s803b"));
        run_seq(IfIdRegister_tc803_seq::type_id::create("s803c"));

        // TC-804: full branch walk in every ordering
        run_seq(IfIdRegister_tc804_seq::type_id::create("s804a"));
        run_seq(IfIdRegister_tc804_seq::type_id::create("s804b"));
        run_seq(IfIdRegister_tc804_seq::type_id::create("s804c"));
        run_seq(IfIdRegister_tc804_seq::type_id::create("s804d"));

        // TC-805: buffer_empty_in in all modes
        run_seq(IfIdRegister_tc805_seq::type_id::create("s805a"));
        run_seq(IfIdRegister_tc805_seq::type_id::create("s805b"));

        // TC-806: long stall → abrupt flush
        run_seq(IfIdRegister_tc806_seq::type_id::create("s806a"));
        run_seq(IfIdRegister_tc806_seq::type_id::create("s806b"));
        run_seq(IfIdRegister_tc806_seq::type_id::create("s806c"));

        // TC-807: async reset line hits — many negedge rst_n events
        run_seq(IfIdRegister_tc807_seq::type_id::create("s807a"));
        run_seq(IfIdRegister_tc807_seq::type_id::create("s807b"));
        run_seq(IfIdRegister_tc807_seq::type_id::create("s807c"));

        // TC-808: all 8 control signal combos x50 — closes COND
        run_seq(IfIdRegister_tc808_seq::type_id::create("s808a"));
        run_seq(IfIdRegister_tc808_seq::type_id::create("s808b"));
        run_seq(IfIdRegister_tc808_seq::type_id::create("s808c"));

        // TC-809: stall-hold with walking-one patterns
        run_seq(IfIdRegister_tc809_seq::type_id::create("s809a"));
        run_seq(IfIdRegister_tc809_seq::type_id::create("s809b"));

        // TC-810: final catch-all 5000-vector random sweep
        // Run last so random fills any residual gaps
        run_seq(IfIdRegister_tc810_seq::type_id::create("s810a"));
        run_seq(IfIdRegister_tc810_seq::type_id::create("s810b"));
        run_seq(IfIdRegister_tc810_seq::type_id::create("s810c"));
        //TC901-TC903---------------------------------------------
        run_seq(IfIdRegister_tc901_seq::type_id::create("s901a"));
        run_seq(IfIdRegister_tc901_seq::type_id::create("s901b"));
        run_seq(IfIdRegister_tc902_seq::type_id::create("s902a"));
        run_seq(IfIdRegister_tc902_seq::type_id::create("s902b"));
        run_seq(IfIdRegister_tc903_seq::type_id::create("s903a"));
        run_seq(IfIdRegister_tc903_seq::type_id::create("s903b"));

        // TC-1001..1005 final coverage closure
        run_seq(IfIdRegister_tc1001_seq::type_id::create("s1001a"));
        run_seq(IfIdRegister_tc1001_seq::type_id::create("s1001b"));
        run_seq(IfIdRegister_tc1002_seq::type_id::create("s1002a"));
        run_seq(IfIdRegister_tc1002_seq::type_id::create("s1002b"));
        run_seq(IfIdRegister_tc1003_seq::type_id::create("s1003a"));
        run_seq(IfIdRegister_tc1003_seq::type_id::create("s1003b"));
        run_seq(IfIdRegister_tc1003_seq::type_id::create("s1003c"));
        run_seq(IfIdRegister_tc1004_seq::type_id::create("s1004a"));
        run_seq(IfIdRegister_tc1004_seq::type_id::create("s1004b"));
        run_seq(IfIdRegister_tc1004_seq::type_id::create("s1004c"));
        run_seq(IfIdRegister_tc1005_seq::type_id::create("s1005a"));
        run_seq(IfIdRegister_tc1005_seq::type_id::create("s1005b"));
        run_seq(IfIdRegister_tc1005_seq::type_id::create("s1005c"));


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


// ============================================================
// EXTENDED TEST — all added sequences TC-121 .. TC-131 in order
//   +UVM_TESTNAME=IfIdRegister_extended_test
// ============================================================
class IfIdRegister_extended_test extends IfIdRegister_base_test;

    `uvm_component_utils(IfIdRegister_extended_test)

    function new(string name = "IfIdRegister_extended_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this, "Extended");
        `uvm_info("IFID_TEST","===== EXTENDED START =====",UVM_LOW)

        run_seq(IfIdRegister_tc121_seq::type_id::create("s121"));
        run_seq(IfIdRegister_tc122_seq::type_id::create("s122"));
        run_seq(IfIdRegister_tc123_seq::type_id::create("s123"));
        run_seq(IfIdRegister_tc124_seq::type_id::create("s124"));
        run_seq(IfIdRegister_tc125_seq::type_id::create("s125"));
        run_seq(IfIdRegister_tc126_seq::type_id::create("s126"));
        run_seq(IfIdRegister_tc127_seq::type_id::create("s127"));
        run_seq(IfIdRegister_tc128_seq::type_id::create("s128"));
        run_seq(IfIdRegister_tc129_seq::type_id::create("s129"));
        run_seq(IfIdRegister_tc130_seq::type_id::create("s130"));
        run_seq(IfIdRegister_tc131_seq::type_id::create("s131"));

        `uvm_info("IFID_TEST","===== EXTENDED COMPLETE =====",UVM_LOW)
        phase.drop_objection(this, "Extended done");
    endtask

    task run_seq(uvm_sequence_base seq);
        `uvm_info("IFID_TEST",
            $sformatf("Starting: %s", seq.get_name()), UVM_LOW)
        seq.start(env.agt.sqr);
        `uvm_info("IFID_TEST",
            $sformatf("Finished: %s", seq.get_name()), UVM_LOW)
    endtask

endclass : IfIdRegister_extended_test

`endif // IFIDREGISTER_TEST_SV
