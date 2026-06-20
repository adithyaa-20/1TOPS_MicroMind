//-----------------------------------------------------------------------
// RegisterFile_test.sv
//-----------------------------------------------------------------------
class RegisterFile_base_test extends uvm_test;
    `uvm_component_utils(RegisterFile_base_test)

    RegisterFile_env env;

    function new(string name = "RegisterFile_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = RegisterFile_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction

endclass

//-------------------------------------------------------------
class RegisterFile_random_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_random_test)

    function new(string name = "RegisterFile_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_random_seq seq;
        phase.raise_objection(this);
        seq = RegisterFile_random_seq::type_id::create("seq");
        seq.num_items = 200;
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
class RegisterFile_x0_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_x0_test)

    function new(string name = "RegisterFile_x0_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_x0_seq seq;
        phase.raise_objection(this);
        seq = RegisterFile_x0_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
class RegisterFile_write_readback_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_write_readback_test)

    function new(string name = "RegisterFile_write_readback_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_write_readback_seq seq;
        phase.raise_objection(this);
        seq = RegisterFile_write_readback_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
class RegisterFile_walk_addr_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_walk_addr_test)

    function new(string name = "RegisterFile_walk_addr_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_walk_addr_seq seq;
        phase.raise_objection(this);
        seq = RegisterFile_walk_addr_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// Regression test: runs every directed sequence plus a random
// tail, intended to be the single target for coverage closure.
//-------------------------------------------------------------
class RegisterFile_full_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_full_test)

    function new(string name = "RegisterFile_full_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        // --- existing sequences ---
        RegisterFile_x0_seq             x0_seq;
        RegisterFile_write_readback_seq wr_rb_seq;
        RegisterFile_walk_addr_seq      walk_seq;
        RegisterFile_random_seq         rand_seq;

        // --- new coverage-closing sequences ---
        RegisterFile_assert_readback_seq  assert_seq;
        RegisterFile_wd_toggle_seq        toggle_seq;
        RegisterFile_cross_coverage_seq   cross_seq;

        phase.raise_objection(this);

        // 1. x0 hardwire check (a_x0_read1 / a_x0_read2 pass-bins)
        x0_seq = RegisterFile_x0_seq::type_id::create("x0_seq");
        x0_seq.start(env.agent.sequencer);

        // 2. Write-readback on every address (basic assertion exercise)
        wr_rb_seq = RegisterFile_write_readback_seq::type_id::create("wr_rb_seq");
        wr_rb_seq.start(env.agent.sequencer);

        // 3. Walk all 32 addresses across rs1/rs2/rd
        walk_seq = RegisterFile_walk_addr_seq::type_id::create("walk_seq");
        walk_seq.start(env.agent.sequencer);

        // 4. ASSERT fix: fires p_write_then_read1 and p_write_then_read2
        //    by keeping rs1/rs2 == rd across consecutive write→read cycles.
        //    Covers rs1-only, rs2-only, and both-match cases.
        assert_seq = RegisterFile_assert_readback_seq::type_id::create("assert_seq");
        assert_seq.start(env.agent.sequencer);

        // 5. TOGGLE fix: walk every wd bit 0→1 and 1→0 explicitly
        //    so all rd1/rd2 output bits toggle through combinational readback.
        toggle_seq = RegisterFile_wd_toggle_seq::type_id::create("toggle_seq");
        toggle_seq.start(env.agent.sequencer);

        // 6. GROUP fix: explicitly hit all 8 bins of cx_write_then_readback
        //    cross (wr × same_rs1_rd × same_rs2_rd) and all cx_wr_rd bins.
        cross_seq = RegisterFile_cross_coverage_seq::type_id::create("cross_seq");
        cross_seq.start(env.agent.sequencer);

        // 7. Random tail to fill any remaining holes
        rand_seq = RegisterFile_random_seq::type_id::create("rand_seq");
        rand_seq.num_items = 500;
        rand_seq.start(env.agent.sequencer);

        phase.drop_objection(this);
    endtask

endclass
