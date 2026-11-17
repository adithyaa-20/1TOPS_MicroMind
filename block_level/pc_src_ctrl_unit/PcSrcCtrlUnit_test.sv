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
// =====================================================================
//  ADDED TESTS
// =====================================================================
class PcSrcCtrlUnit_mret_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_mret_test)
    function new(string name = "PcSrcCtrlUnit_mret_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_mret_seq seq = PcSrcCtrlUnit_mret_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_branch_taken_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_branch_taken_test)
    function new(string name = "PcSrcCtrlUnit_branch_taken_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_branch_taken_seq seq = PcSrcCtrlUnit_branch_taken_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_branch_nottaken_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_branch_nottaken_test)
    function new(string name = "PcSrcCtrlUnit_branch_nottaken_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_branch_nottaken_seq seq = PcSrcCtrlUnit_branch_nottaken_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_jal_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_jal_test)
    function new(string name = "PcSrcCtrlUnit_jal_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_jal_seq seq = PcSrcCtrlUnit_jal_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_jalr_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_jalr_test)
    function new(string name = "PcSrcCtrlUnit_jalr_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_jalr_seq seq = PcSrcCtrlUnit_jalr_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_default_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_default_test)
    function new(string name = "PcSrcCtrlUnit_default_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_default_seq seq = PcSrcCtrlUnit_default_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_bit4_toggle_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_bit4_toggle_test)
    function new(string name = "PcSrcCtrlUnit_bit4_toggle_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_bit4_toggle_seq seq = PcSrcCtrlUnit_bit4_toggle_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_trap_toggle_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_trap_toggle_test)
    function new(string name = "PcSrcCtrlUnit_trap_toggle_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_trap_toggle_seq seq = PcSrcCtrlUnit_trap_toggle_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_priority_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_priority_test)
    function new(string name = "PcSrcCtrlUnit_priority_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_priority_seq seq = PcSrcCtrlUnit_priority_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_opcode_exhaustive_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_opcode_exhaustive_test)
    function new(string name = "PcSrcCtrlUnit_opcode_exhaustive_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_opcode_sweep_seq seq = PcSrcCtrlUnit_opcode_sweep_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_bitflip_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_bitflip_test)
    function new(string name = "PcSrcCtrlUnit_bitflip_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_bitflip_seq seq = PcSrcCtrlUnit_bitflip_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_transition_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_transition_test)
    function new(string name = "PcSrcCtrlUnit_transition_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_transition_seq seq = PcSrcCtrlUnit_transition_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_stress_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_stress_test)
    function new(string name = "PcSrcCtrlUnit_stress_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_random_seq seq = PcSrcCtrlUnit_random_seq::type_id::create("seq");
        seq.num_items = 2000;
        seq.wide      = 0;
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_wide_random_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_wide_random_test)
    function new(string name = "PcSrcCtrlUnit_wide_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_random_seq seq = PcSrcCtrlUnit_random_seq::type_id::create("seq");
        seq.num_items = 1000;
        seq.wide      = 1;
        seq.start(env.agent.sequencer);
    endtask
endclass
class PcSrcCtrlUnit_extended_test extends PcSrcCtrlUnit_base_test;
    `uvm_component_utils(PcSrcCtrlUnit_extended_test)
    function new(string name = "PcSrcCtrlUnit_extended_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_test_body(uvm_phase phase);
        PcSrcCtrlUnit_priority_seq     prio_seq  = PcSrcCtrlUnit_priority_seq::type_id::create("prio_seq");
        PcSrcCtrlUnit_opcode_sweep_seq sweep_seq = PcSrcCtrlUnit_opcode_sweep_seq::type_id::create("sweep_seq");
        PcSrcCtrlUnit_bitflip_seq      flip_seq  = PcSrcCtrlUnit_bitflip_seq::type_id::create("flip_seq");
        PcSrcCtrlUnit_transition_seq   trans_seq = PcSrcCtrlUnit_transition_seq::type_id::create("trans_seq");
        PcSrcCtrlUnit_random_seq       wide_seq  = PcSrcCtrlUnit_random_seq::type_id::create("wide_seq");
        wide_seq.num_items = 1000;
        wide_seq.wide      = 1;
        prio_seq.start(env.agent.sequencer);
        sweep_seq.start(env.agent.sequencer);
        flip_seq.start(env.agent.sequencer);
        trans_seq.start(env.agent.sequencer);
        wide_seq.start(env.agent.sequencer);
    endtask
endclass
`endif
