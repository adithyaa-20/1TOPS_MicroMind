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

//=====================================================================
// EXTRA TESTS
// Each new test sets a 20ns drain time so the monitor/scoreboard get to
// sample the final driven item before the run phase ends.
//=====================================================================

//-------------------------------------------------------------
// Back-to-back overwrite: last write wins
//-------------------------------------------------------------
class RegisterFile_overwrite_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_overwrite_test)

    function new(string name = "RegisterFile_overwrite_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_overwrite_seq seq;
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);
        seq = RegisterFile_overwrite_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// reg_wr=0 must not modify state or pass wd through
//-------------------------------------------------------------
class RegisterFile_write_disable_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_write_disable_test)

    function new(string name = "RegisterFile_write_disable_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_write_disable_seq seq;
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);
        seq = RegisterFile_write_disable_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// Writes to x0 are ignored; neighbours undisturbed
//-------------------------------------------------------------
class RegisterFile_x0_write_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_x0_write_test)

    function new(string name = "RegisterFile_x0_write_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_x0_write_seq seq;
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);
        seq = RegisterFile_x0_write_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// Same-cycle read of a register being written returns the old value
//-------------------------------------------------------------
class RegisterFile_read_during_write_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_read_during_write_test)

    function new(string name = "RegisterFile_read_during_write_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_read_during_write_seq seq;
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);
        seq = RegisterFile_read_during_write_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// Corner data patterns across all registers
//-------------------------------------------------------------
class RegisterFile_data_pattern_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_data_pattern_test)

    function new(string name = "RegisterFile_data_pattern_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_data_pattern_seq seq;
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);
        seq = RegisterFile_data_pattern_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// Register isolation / no cross-talk
//-------------------------------------------------------------
class RegisterFile_isolation_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_isolation_test)

    function new(string name = "RegisterFile_isolation_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_isolation_seq seq;
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);
        seq = RegisterFile_isolation_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// All 1024 (rs1, rs2) read pairs
//-------------------------------------------------------------
class RegisterFile_all_pairs_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_all_pairs_test)

    function new(string name = "RegisterFile_all_pairs_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_all_pairs_seq seq;
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);
        seq = RegisterFile_all_pairs_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// Back-to-back dependent write chain
//-------------------------------------------------------------
class RegisterFile_write_chain_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_write_chain_test)

    function new(string name = "RegisterFile_write_chain_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_write_chain_seq seq;
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);
        seq = RegisterFile_write_chain_seq::type_id::create("seq");
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// Hazard-heavy random: small address windows so ports collide often
//-------------------------------------------------------------
class RegisterFile_hazard_random_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_hazard_random_test)

    function new(string name = "RegisterFile_hazard_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_hazard_random_seq seq;
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);

        // x0..x3 window
        seq = RegisterFile_hazard_random_seq::type_id::create("seq_w3");
        seq.num_items = 2000;
        seq.max_addr  = 3;
        seq.start(env.agent.sequencer);

        // x0/x1 ping-pong
        seq = RegisterFile_hazard_random_seq::type_id::create("seq_w1");
        seq.num_items = 500;
        seq.max_addr  = 1;
        seq.start(env.agent.sequencer);

        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// Long unconstrained random soak
//-------------------------------------------------------------
class RegisterFile_stress_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_stress_test)

    function new(string name = "RegisterFile_stress_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_random_seq seq;
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);
        seq = RegisterFile_random_seq::type_id::create("seq");
        seq.num_items = 5000;
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// Extended regression: every new sequence, then the hazard-heavy
// and random tails. Run alongside RegisterFile_full_test.
//-------------------------------------------------------------
class RegisterFile_extended_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_extended_test)

    function new(string name = "RegisterFile_extended_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        RegisterFile_overwrite_seq          overwrite_seq;
        RegisterFile_write_disable_seq      wr_dis_seq;
        RegisterFile_x0_write_seq           x0_wr_seq;
        RegisterFile_read_during_write_seq  rdw_seq;
        RegisterFile_data_pattern_seq       pattern_seq;
        RegisterFile_isolation_seq          iso_seq;
        RegisterFile_all_pairs_seq          pairs_seq;
        RegisterFile_write_chain_seq        chain_seq;
        RegisterFile_hazard_random_seq      hazard_seq;
        RegisterFile_random_seq             rand_seq;

        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);

        overwrite_seq = RegisterFile_overwrite_seq::type_id::create("overwrite_seq");
        overwrite_seq.start(env.agent.sequencer);

        wr_dis_seq = RegisterFile_write_disable_seq::type_id::create("wr_dis_seq");
        wr_dis_seq.start(env.agent.sequencer);

        x0_wr_seq = RegisterFile_x0_write_seq::type_id::create("x0_wr_seq");
        x0_wr_seq.start(env.agent.sequencer);

        rdw_seq = RegisterFile_read_during_write_seq::type_id::create("rdw_seq");
        rdw_seq.start(env.agent.sequencer);

        pattern_seq = RegisterFile_data_pattern_seq::type_id::create("pattern_seq");
        pattern_seq.start(env.agent.sequencer);

        iso_seq = RegisterFile_isolation_seq::type_id::create("iso_seq");
        iso_seq.start(env.agent.sequencer);

        pairs_seq = RegisterFile_all_pairs_seq::type_id::create("pairs_seq");
        pairs_seq.start(env.agent.sequencer);

        chain_seq = RegisterFile_write_chain_seq::type_id::create("chain_seq");
        chain_seq.start(env.agent.sequencer);

        hazard_seq = RegisterFile_hazard_random_seq::type_id::create("hazard_seq");
        hazard_seq.num_items = 1000;
        hazard_seq.max_addr  = 3;
        hazard_seq.start(env.agent.sequencer);

        rand_seq = RegisterFile_random_seq::type_id::create("rand_seq");
        rand_seq.num_items = 1000;
        rand_seq.start(env.agent.sequencer);

        phase.drop_objection(this);
    endtask

endclass

//-------------------------------------------------------------
// Mid-run reset. Needs the rst_ctrl hook in RegisterFile_if.sv and
// RegisterFile_tb_top.sv.
//   Part 1: fill, read back, reset between sequences, read all -> zeros
//   Part 2: reset asserted at several points in the middle of random
//           traffic, then fill/read-all again after each release
// The scoreboard clears its shadow array whenever the monitor sees
// rst_n=0, so any register that survives reset shows up as a mismatch.
//-------------------------------------------------------------
class RegisterFile_reset_test extends RegisterFile_base_test;
    `uvm_component_utils(RegisterFile_reset_test)

    virtual RegisterFile_if vif;

    function new(string name = "RegisterFile_reset_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual RegisterFile_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Virtual interface not set for reset test via config_db")
    endfunction

    // Hold reset low for 'cycles' clocks, synchronous to clk
    task apply_reset(int unsigned cycles = 3);
        @(posedge vif.clk);
        vif.rst_ctrl <= 1'b0;
        repeat (cycles) @(posedge vif.clk);
        vif.rst_ctrl <= 1'b1;
    endtask

    task run_phase(uvm_phase phase);
        RegisterFile_fill_seq     fill_seq;
        RegisterFile_read_all_seq rd_seq;
        RegisterFile_random_seq   rand_seq;
        int unsigned              delays[3] = '{7, 40, 123};

        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);

        // ---- Part 1: reset between sequences ----
        fill_seq = RegisterFile_fill_seq::type_id::create("fill_seq");
        fill_seq.start(env.agent.sequencer);
        rd_seq = RegisterFile_read_all_seq::type_id::create("rd_seq_pre");
        rd_seq.start(env.agent.sequencer);          // values visible

        apply_reset(3);

        rd_seq = RegisterFile_read_all_seq::type_id::create("rd_seq_post");
        rd_seq.start(env.agent.sequencer);          // must be all zeros

        // ---- Part 2: reset in the middle of random traffic ----
        foreach (delays[i]) begin
            fill_seq = RegisterFile_fill_seq::type_id::create($sformatf("fill_%0d", i));
            fill_seq.start(env.agent.sequencer);

            rand_seq = RegisterFile_random_seq::type_id::create($sformatf("rand_%0d", i));
            rand_seq.num_items = 300;
            fork
                rand_seq.start(env.agent.sequencer);
                begin
                    repeat (delays[i]) @(posedge vif.clk);
                    apply_reset(3 + i);             // 3, 4, 5 cycles
                end
            join

            rd_seq = RegisterFile_read_all_seq::type_id::create($sformatf("rd_%0d", i));
            rd_seq.start(env.agent.sequencer);
        end

        phase.drop_objection(this);
    endtask

endclass
