`ifndef IDIEREGISTER_TEST_SV
`define IDIEREGISTER_TEST_SV

// ============================================================
// FILE    : IdIeRegister_test.sv
// DUT     : IdIeRegister
// PURPOSE : All UVM test classes.
//           IdIeRegister_base_test  — creates env, topology dump
//           IdIeRegister_<tc>_test  — one per test case
//           IdIeRegister_regression_test — runs all in plan order
// ============================================================

// ============================================================
// BASE TEST
// ============================================================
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
        uvm_top.set_timeout(500_000_000, 1);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        `uvm_info("IDIE_TEST","UVM Topology:", UVM_LOW)
        uvm_top.print_topology();
    endfunction

    virtual task run_phase(uvm_phase phase);
        `uvm_fatal("IDIE_TEST","run_phase must be overridden")
    endtask

    function void report_phase(uvm_phase phase);
        uvm_report_server svr = uvm_report_server::get_server();
        int err   = svr.get_severity_count(UVM_ERROR);
        int fatal = svr.get_severity_count(UVM_FATAL);
        `uvm_info("IDIE_TEST", $sformatf(
            "\n╔══════════════════════════════════════════╗\
             \n║  TEST RESULT : %-26s  ║\
             \n║  Test  : %-32s  ║\
             \n║  Errors: %-5d  Fatals: %-5d             ║\
             \n╚══════════════════════════════════════════╝",
            (err==0 && fatal==0) ? "PASSED" : "FAILED",
            get_full_name(), err, fatal
        ), UVM_LOW)
    endfunction

endclass : IdIeRegister_base_test


// ─────────────────────────────────────────────────────────────
// Macro — one test class per sequence, minimal boilerplate
// ─────────────────────────────────────────────────────────────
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
        phase.raise_objection(this, `"TC_CLASS`");              \
        seq.start(env.agt.sqr);                                 \
        phase.drop_objection(this, `"TC_CLASS done`");          \
    endtask                                                     \
endclass

// ── Sanity ────────────────────────────────────────────────────
`IDIE_TEST(IdIeRegister_sanity_test,  IdIeRegister_sanity_seq)

// ── Directed TC-101..105 ──────────────────────────────────────
`IDIE_TEST(IdIeRegister_tc101_test,  IdIeRegister_tc101_seq)
`IDIE_TEST(IdIeRegister_tc102_test,  IdIeRegister_tc102_seq)
`IDIE_TEST(IdIeRegister_tc103_test,  IdIeRegister_tc103_seq)
`IDIE_TEST(IdIeRegister_tc104_test,  IdIeRegister_tc104_seq)
`IDIE_TEST(IdIeRegister_tc105_test,  IdIeRegister_tc105_seq)
`IDIE_TEST(IdIeRegister_tc106_test,  IdIeRegister_tc106_seq)
`IDIE_TEST(IdIeRegister_tc107_test,  IdIeRegister_tc107_seq)
`IDIE_TEST(IdIeRegister_tc108_test,  IdIeRegister_tc108_seq)
`IDIE_TEST(IdIeRegister_tc109_test,  IdIeRegister_tc109_seq)
`IDIE_TEST(IdIeRegister_tc110_test,  IdIeRegister_tc110_seq)
`IDIE_TEST(IdIeRegister_tc111_test,  IdIeRegister_tc111_seq)
`IDIE_TEST(IdIeRegister_tc112_test,  IdIeRegister_tc112_seq)
`IDIE_TEST(IdIeRegister_tc113_test,  IdIeRegister_tc113_seq)
`IDIE_TEST(IdIeRegister_tc114_test,  IdIeRegister_tc114_seq)
`IDIE_TEST(IdIeRegister_tc115_test,  IdIeRegister_tc115_seq)
`IDIE_TEST(IdIeRegister_tc116_test,  IdIeRegister_tc116_seq)
`IDIE_TEST(IdIeRegister_tc117_test,  IdIeRegister_tc117_seq)
`IDIE_TEST(IdIeRegister_tc118_test,  IdIeRegister_tc118_seq)
`IDIE_TEST(IdIeRegister_tc119_test,  IdIeRegister_tc119_seq)
`IDIE_TEST(IdIeRegister_tc120_test,  IdIeRegister_tc120_seq)
// ── Random TC-201..202 ────────────────────────────────────────
`IDIE_TEST(IdIeRegister_tc201_test,  IdIeRegister_tc201_seq)
`IDIE_TEST(IdIeRegister_tc202_test,  IdIeRegister_tc202_seq)

// ── Constrained TC-303 ───────────────────────────────────────
`IDIE_TEST(IdIeRegister_tc303_test,  IdIeRegister_tc303_seq)
`IDIE_TEST(IdIeRegister_tc301_test,  IdIeRegister_tc301_seq)
`IDIE_TEST(IdIeRegister_tc302_test,  IdIeRegister_tc302_seq)
`IDIE_TEST(IdIeRegister_tc304_test,  IdIeRegister_tc304_seq)
`IDIE_TEST(IdIeRegister_tc305_test,  IdIeRegister_tc305_seq)
`IDIE_TEST(IdIeRegister_tc401_test,  IdIeRegister_tc401_seq)
`IDIE_TEST(IdIeRegister_tc402_test,  IdIeRegister_tc402_seq)
`IDIE_TEST(IdIeRegister_tc403_test,  IdIeRegister_tc403_seq)
`IDIE_TEST(IdIeRegister_tc404_test,  IdIeRegister_tc404_seq)
`IDIE_TEST(IdIeRegister_tc405_test,  IdIeRegister_tc405_seq)
`IDIE_TEST(IdIeRegister_tc406_test,  IdIeRegister_tc406_seq)
`IDIE_TEST(IdIeRegister_tc407_test,  IdIeRegister_tc407_seq)
`IDIE_TEST(IdIeRegister_tc408_test,  IdIeRegister_tc408_seq)
`IDIE_TEST(IdIeRegister_tc501_test,  IdIeRegister_tc501_seq)
`IDIE_TEST(IdIeRegister_tc502_test,  IdIeRegister_tc502_seq)
`IDIE_TEST(IdIeRegister_tc503_test,  IdIeRegister_tc503_seq)
`IDIE_TEST(IdIeRegister_tc504_test,  IdIeRegister_tc504_seq)
`IDIE_TEST(IdIeRegister_tc602_test,  IdIeRegister_tc602_seq)
`IDIE_TEST(IdIeRegister_tc603_test,  IdIeRegister_tc603_seq)

// ── Stress TC-601 ────────────────────────────────────────────
`IDIE_TEST(IdIeRegister_tc601_test,  IdIeRegister_tc601_seq)

// ── Coverage closure TC-901..912 ─────────────────────────────
`IDIE_TEST(IdIeRegister_tc901_test,  IdIeRegister_tc901_seq)
`IDIE_TEST(IdIeRegister_tc902_test,  IdIeRegister_tc902_seq)
`IDIE_TEST(IdIeRegister_tc903_test,  IdIeRegister_tc903_seq)
`IDIE_TEST(IdIeRegister_tc904_test,  IdIeRegister_tc904_seq)
`IDIE_TEST(IdIeRegister_tc905_test,  IdIeRegister_tc905_seq)
`IDIE_TEST(IdIeRegister_tc906_test,  IdIeRegister_tc906_seq)
`IDIE_TEST(IdIeRegister_tc907_test,  IdIeRegister_tc907_seq)
`IDIE_TEST(IdIeRegister_tc908_test,  IdIeRegister_tc908_seq)
`IDIE_TEST(IdIeRegister_tc909_test,  IdIeRegister_tc909_seq)
`IDIE_TEST(IdIeRegister_tc910_test, IdIeRegister_tc910_seq)
`IDIE_TEST(IdIeRegister_tc911_test, IdIeRegister_tc911_seq)
`IDIE_TEST(IdIeRegister_tc912_test, IdIeRegister_tc912_seq)

// ============================================================
// FULL REGRESSION TEST
// ============================================================
class IdIeRegister_regression_test extends IdIeRegister_base_test;

    `uvm_component_utils(IdIeRegister_regression_test)

    function new(string name = "IdIeRegister_regression_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this, "Regression");
        `uvm_info("IDIE_TEST","===== REGRESSION START =====",UVM_LOW)

        run_seq(IdIeRegister_sanity_seq::type_id::create("s001"));

        run_seq(IdIeRegister_tc101_seq::type_id::create("s101"));
        run_seq(IdIeRegister_tc102_seq::type_id::create("s102"));
        run_seq(IdIeRegister_tc103_seq::type_id::create("s103"));
        run_seq(IdIeRegister_tc104_seq::type_id::create("s104"));
        run_seq(IdIeRegister_tc105_seq::type_id::create("s105"));
	run_seq(IdIeRegister_tc106_seq::type_id::create("s106"));
        run_seq(IdIeRegister_tc107_seq::type_id::create("s107"));
        run_seq(IdIeRegister_tc108_seq::type_id::create("s108"));
        run_seq(IdIeRegister_tc109_seq::type_id::create("s109"));
        run_seq(IdIeRegister_tc110_seq::type_id::create("s110"));
        run_seq(IdIeRegister_tc111_seq::type_id::create("s111"));
        run_seq(IdIeRegister_tc112_seq::type_id::create("s112"));
        run_seq(IdIeRegister_tc113_seq::type_id::create("s113"));
        run_seq(IdIeRegister_tc114_seq::type_id::create("s114"));
        run_seq(IdIeRegister_tc115_seq::type_id::create("s115"));
        run_seq(IdIeRegister_tc116_seq::type_id::create("s116"));
        run_seq(IdIeRegister_tc117_seq::type_id::create("s117"));
        run_seq(IdIeRegister_tc118_seq::type_id::create("s118"));
        run_seq(IdIeRegister_tc119_seq::type_id::create("s119"));
        run_seq(IdIeRegister_tc120_seq::type_id::create("s120"));

        run_seq(IdIeRegister_tc201_seq::type_id::create("s201"));
        run_seq(IdIeRegister_tc201_seq::type_id::create("s201b"));
        run_seq(IdIeRegister_tc201_seq::type_id::create("s201c"));
        run_seq(IdIeRegister_tc202_seq::type_id::create("s202"));
        run_seq(IdIeRegister_tc202_seq::type_id::create("s202b"));
        run_seq(IdIeRegister_tc202_seq::type_id::create("s202c"));

        run_seq(IdIeRegister_tc303_seq::type_id::create("s303"));
        run_seq(IdIeRegister_tc303_seq::type_id::create("s303b"));
        run_seq(IdIeRegister_tc303_seq::type_id::create("s303c"));
	run_seq(IdIeRegister_tc301_seq::type_id::create("s301"));
        run_seq(IdIeRegister_tc301_seq::type_id::create("s301b"));
        run_seq(IdIeRegister_tc302_seq::type_id::create("s302"));
        run_seq(IdIeRegister_tc302_seq::type_id::create("s302b"));
        run_seq(IdIeRegister_tc304_seq::type_id::create("s304"));
        run_seq(IdIeRegister_tc304_seq::type_id::create("s304b"));
        run_seq(IdIeRegister_tc305_seq::type_id::create("s305"));
        run_seq(IdIeRegister_tc305_seq::type_id::create("s305b"));

        run_seq(IdIeRegister_tc401_seq::type_id::create("s401"));
        run_seq(IdIeRegister_tc402_seq::type_id::create("s402"));
        run_seq(IdIeRegister_tc403_seq::type_id::create("s403"));
        run_seq(IdIeRegister_tc404_seq::type_id::create("s404"));
        run_seq(IdIeRegister_tc405_seq::type_id::create("s405"));
        run_seq(IdIeRegister_tc406_seq::type_id::create("s406"));
        run_seq(IdIeRegister_tc407_seq::type_id::create("s407"));
        run_seq(IdIeRegister_tc408_seq::type_id::create("s408"));

        run_seq(IdIeRegister_tc501_seq::type_id::create("s501"));
        run_seq(IdIeRegister_tc501_seq::type_id::create("s501b"));
        run_seq(IdIeRegister_tc502_seq::type_id::create("s502"));
        run_seq(IdIeRegister_tc502_seq::type_id::create("s502b"));
        run_seq(IdIeRegister_tc503_seq::type_id::create("s503"));
        run_seq(IdIeRegister_tc503_seq::type_id::create("s503b"));
        run_seq(IdIeRegister_tc504_seq::type_id::create("s504"));
        run_seq(IdIeRegister_tc504_seq::type_id::create("s504b"));

        run_seq(IdIeRegister_tc602_seq::type_id::create("s602"));
        run_seq(IdIeRegister_tc602_seq::type_id::create("s602b"));
        run_seq(IdIeRegister_tc603_seq::type_id::create("s603"));
        run_seq(IdIeRegister_tc603_seq::type_id::create("s603b"));

        run_seq(IdIeRegister_tc601_seq::type_id::create("s601"));
        run_seq(IdIeRegister_tc601_seq::type_id::create("s601b"));
        run_seq(IdIeRegister_tc601_seq::type_id::create("s601c"));

        // ── Coverage closure TC-901..909 ─────────────────────
        run_seq(IdIeRegister_tc901_seq::type_id::create("s901a"));
        run_seq(IdIeRegister_tc901_seq::type_id::create("s901b"));
        run_seq(IdIeRegister_tc901_seq::type_id::create("s901c"));

        run_seq(IdIeRegister_tc902_seq::type_id::create("s902a"));
        run_seq(IdIeRegister_tc902_seq::type_id::create("s902b"));
        run_seq(IdIeRegister_tc902_seq::type_id::create("s902c"));

        run_seq(IdIeRegister_tc903_seq::type_id::create("s903a"));
        run_seq(IdIeRegister_tc903_seq::type_id::create("s903b"));
        run_seq(IdIeRegister_tc903_seq::type_id::create("s903c"));

        run_seq(IdIeRegister_tc904_seq::type_id::create("s904a"));
        run_seq(IdIeRegister_tc904_seq::type_id::create("s904b"));
        run_seq(IdIeRegister_tc904_seq::type_id::create("s904c"));

        run_seq(IdIeRegister_tc905_seq::type_id::create("s905a"));
        run_seq(IdIeRegister_tc905_seq::type_id::create("s905b"));
        run_seq(IdIeRegister_tc905_seq::type_id::create("s905c"));

        run_seq(IdIeRegister_tc906_seq::type_id::create("s906a"));
        run_seq(IdIeRegister_tc906_seq::type_id::create("s906b"));
        run_seq(IdIeRegister_tc906_seq::type_id::create("s906c"));

        run_seq(IdIeRegister_tc907_seq::type_id::create("s907a"));
        run_seq(IdIeRegister_tc907_seq::type_id::create("s907b"));
        run_seq(IdIeRegister_tc907_seq::type_id::create("s907c"));
        run_seq(IdIeRegister_tc907_seq::type_id::create("s907d"));
        run_seq(IdIeRegister_tc907_seq::type_id::create("s907e"));

        run_seq(IdIeRegister_tc908_seq::type_id::create("s908a"));
        run_seq(IdIeRegister_tc908_seq::type_id::create("s908b"));
        run_seq(IdIeRegister_tc908_seq::type_id::create("s908c"));

        run_seq(IdIeRegister_tc909_seq::type_id::create("s909a"));
        run_seq(IdIeRegister_tc909_seq::type_id::create("s909b"));
        run_seq(IdIeRegister_tc909_seq::type_id::create("s909c"));
        run_seq(IdIeRegister_tc910_seq::type_id::create("s910"));
        run_seq(IdIeRegister_tc911_seq::type_id::create("s911"));
        run_seq(IdIeRegister_tc912_seq::type_id::create("s912"));

        // ── Final random sweep to fill residual gaps ──────────
        repeat(20) begin
            run_seq(IdIeRegister_tc201_seq::type_id::create("cov_norm"));
            run_seq(IdIeRegister_tc202_seq::type_id::create("cov_flush"));
            run_seq(IdIeRegister_tc303_seq::type_id::create("cov_mix"));
        end

        `uvm_info("IDIE_TEST","===== REGRESSION COMPLETE =====",UVM_LOW)
        phase.drop_objection(this, "Regression done");
    endtask

    task run_seq(uvm_sequence_base seq);
        `uvm_info("IDIE_TEST",
            $sformatf("Starting: %s", seq.get_name()), UVM_LOW)
        seq.start(env.agt.sqr);
        `uvm_info("IDIE_TEST",
            $sformatf("Finished: %s", seq.get_name()), UVM_LOW)
    endtask

endclass : IdIeRegister_regression_test

`endif // IDIEREGISTER_TEST_SV
