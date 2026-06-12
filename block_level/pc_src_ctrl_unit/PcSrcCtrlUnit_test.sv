`ifndef PCSRCCTRLUNIT_TEST_SV
`define PCSRCCTRLUNIT_TEST_SV
// ─── Base test ───────────────────────────────────────────────────
class PcSrcCtrlUnit_base_test extends uvm_test;
    `uvm_component_utils(PcSrcCtrlUnit_base_test)
    PcSrcCtrlUnit_env env;
    function new(string name = "PcSrcCtrlUnit_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = PcSrcCtrlUnit_env::type_id::create("env", this);
    endfunction
    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_test_body(phase);
        #10;
        phase.drop_objection(this);
    endtask
    virtual task run_test_body(uvm_phase phase);
    endtask
endclass
// ─── Random test ─────────────────────────────────────────────────
class PcSrcCtrlUnit_random_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_random_test)
    function new(string name = "PcSrcCtrlUnit_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_base_seq seq = PcSrcCtrlUnit_base_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
// ─── Trap test ───────────────────────────────────────────────────
class PcSrcCtrlUnit_trap_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_trap_test)
    function new(string name = "PcSrcCtrlUnit_trap_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_trap_seq seq = PcSrcCtrlUnit_trap_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
// ─── Full regression test ────────────────────────────────────────
class PcSrcCtrlUnit_regression_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_regression_test)
    function new(string name = "PcSrcCtrlUnit_regression_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_base_seq          rand_seq        = PcSrcCtrlUnit_base_seq::type_id::create("rand_seq");
        PcSrcCtrlUnit_trap_seq          trap_seq        = PcSrcCtrlUnit_trap_seq::type_id::create("trap_seq");
        PcSrcCtrlUnit_trap_toggle_seq   trap_toggle_seq = PcSrcCtrlUnit_trap_toggle_seq::type_id::create("trap_toggle_seq");
        PcSrcCtrlUnit_mret_seq          mret_seq        = PcSrcCtrlUnit_mret_seq::type_id::create("mret_seq");
        PcSrcCtrlUnit_branch_taken_seq  brnch_seq       = PcSrcCtrlUnit_branch_taken_seq::type_id::create("brnch_seq");
        PcSrcCtrlUnit_jal_seq           jal_seq         = PcSrcCtrlUnit_jal_seq::type_id::create("jal_seq");
        PcSrcCtrlUnit_jalr_seq          jalr_seq        = PcSrcCtrlUnit_jalr_seq::type_id::create("jalr_seq");
        PcSrcCtrlUnit_default_seq       default_seq     = PcSrcCtrlUnit_default_seq::type_id::create("default_seq");
        PcSrcCtrlUnit_bit4_toggle_seq   bit4_seq        = PcSrcCtrlUnit_bit4_toggle_seq::type_id::create("bit4_seq");
        PcSrcCtrlUnit_branch_nottaken_seq brnch_nt_seq = PcSrcCtrlUnit_branch_nottaken_seq::type_id::create("brnch_nt_seq");

	rand_seq.start(env.agent.sequencer);
        trap_seq.start(env.agent.sequencer);
        trap_toggle_seq.start(env.agent.sequencer);
        mret_seq.start(env.agent.sequencer);
        brnch_seq.start(env.agent.sequencer);
        brnch_nt_seq.start(env.agent.sequencer);
        jal_seq.start(env.agent.sequencer);
        jalr_seq.start(env.agent.sequencer);
        default_seq.start(env.agent.sequencer);
        bit4_seq.start(env.agent.sequencer);
    endtask
endclass
`endif
