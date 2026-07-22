`ifndef IDIEREGISTER_TEST_SV
`define IDIEREGISTER_TEST_SV

//==========================================================================
// Base test: builds the env, common phase plumbing.
//==========================================================================
class IdIeRegister_base_test extends uvm_test;

    `uvm_component_utils(IdIeRegister_base_test)

    IdIeRegister_env env;

    function new(string name = "IdIeRegister_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = IdIeRegister_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction

    task run_phase(uvm_phase phase);
        phase.phase_done.set_drain_time(this, 50);
    endtask

endclass

//==========================================================================
// Sanity test: short, quick-turnaround random check (default TESTNAME
// target for basic run.sh smoke invocations).
//==========================================================================
class IdIeRegister_sanity_test extends IdIeRegister_base_test;

    `uvm_component_utils(IdIeRegister_sanity_test)

    function new(string name = "IdIeRegister_sanity_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        IdIeRegister_random_seq seq;
        phase.raise_objection(this);

        seq = IdIeRegister_random_seq::type_id::create("seq");
        seq.num_items = 30;
        seq.start(env.agent.sequencer);

        phase.drop_objection(this);
    endtask

endclass

//==========================================================================
// Full regression test: runs the mixed regression sequence covering reset
// recovery, random traffic, flush, stall, flush+stall, and rd/pc boundary
// sweeps in one shot.
//==========================================================================
class IdIeRegister_regression_test extends IdIeRegister_base_test;

    `uvm_component_utils(IdIeRegister_regression_test)

    function new(string name = "IdIeRegister_regression_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        IdIeRegister_regression_seq seq;
        phase.raise_objection(this);

        seq = IdIeRegister_regression_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);

        phase.drop_objection(this);
    endtask

endclass

//==========================================================================
// Directed flush-only test.
//==========================================================================
class IdIeRegister_flush_test extends IdIeRegister_base_test;

    `uvm_component_utils(IdIeRegister_flush_test)

    function new(string name = "IdIeRegister_flush_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        IdIeRegister_flush_seq seq;
        phase.raise_objection(this);

        seq = IdIeRegister_flush_seq::type_id::create("seq");
        seq.num_items = 50;
        seq.start(env.agent.sequencer);

        phase.drop_objection(this);
    endtask

endclass

//==========================================================================
// Directed stall-only test.
//==========================================================================
class IdIeRegister_stall_test extends IdIeRegister_base_test;

    `uvm_component_utils(IdIeRegister_stall_test)

    function new(string name = "IdIeRegister_stall_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        IdIeRegister_stall_seq seq;
        phase.raise_objection(this);

        seq = IdIeRegister_stall_seq::type_id::create("seq");
        seq.num_items = 50;
        seq.start(env.agent.sequencer);

        phase.drop_objection(this);
    endtask

endclass

`endif
