//==========================================================================
// decode_stage_test.sv
// Base test + all scenario variants (directed / random) in one file,
// per the simplified stage-level convention: no separate vseq files.
//==========================================================================

class decode_stage_base_test extends uvm_test;
    `uvm_component_utils(decode_stage_base_test)

    decode_stage_env env;

    function new(string name = "decode_stage_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = decode_stage_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction

    // Guard rail: decode_stage_base_test has no stimulus of its own.
    // Every real test extends this class and overrides run_phase below.
    // If this base class is ever invoked directly (e.g. run.sh with no
    // argument), fail loudly instead of silently finishing at time 0
    // with zero transactions and zero coverage - which is what happened
    // before this guard was added.
    task run_phase(uvm_phase phase);
        `uvm_fatal("NO_TEST", "decode_stage_base_test has no stimulus - run a derived test class instead (e.g. decode_stage_random_test)")
    endtask

endclass : decode_stage_base_test


// -------------------------------------------------------------------
// Directed - drives a handful of hand-picked instructions
// -------------------------------------------------------------------
class decode_stage_directed_test extends decode_stage_base_test;
    `uvm_component_utils(decode_stage_directed_test)

    function new(string name = "decode_stage_directed_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        decode_stage_directed_seq seq;
        phase.raise_objection(this);

        seq = decode_stage_directed_seq::type_id::create("seq");
        // example: R-type add x3, x1, x2  (op_code=0110011, fn3=000, fn7=0000000)
        assert(seq.randomize() with {
            instr_out == 32'h002080B3;  // add x1, x1, x2
            reg_wr_ie == 1'b0;
            result_ex == 32'h0;
            rd_ie     == 5'd0;
        });
        seq.start(env.ds_agent.sqr);

        #100ns;
        phase.drop_objection(this);
    endtask

endclass : decode_stage_directed_test


// -------------------------------------------------------------------
// Random - free-running randomized stimulus
// -------------------------------------------------------------------
class decode_stage_random_test extends decode_stage_base_test;
    `uvm_component_utils(decode_stage_random_test)

    function new(string name = "decode_stage_random_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        decode_stage_random_seq seq;
        phase.raise_objection(this);

        seq = decode_stage_random_seq::type_id::create("seq");
        assert(seq.randomize() with { num_txns == 200; });
        seq.start(env.ds_agent.sqr);

        #200ns;
        phase.drop_objection(this);
    endtask

endclass : decode_stage_random_test


// -------------------------------------------------------------------
// Corner - writeback/decode same-cycle hazard scenarios
// -------------------------------------------------------------------
class decode_stage_corner_test extends decode_stage_base_test;
    `uvm_component_utils(decode_stage_corner_test)

    function new(string name = "decode_stage_corner_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        decode_stage_directed_seq seq;
        phase.raise_objection(this);

        // decode reads rs1==rd_ie while a writeback to that same register
        // is active this cycle - checks RegisterFile write/read collision
        seq = decode_stage_directed_seq::type_id::create("seq");
        assert(seq.randomize() with {
            instr_out == 32'h001081B3; // add x3, x1, x1  (rs1=x1)
            reg_wr_ie == 1'b1;
            rd_ie     == 5'd1;         // writeback target == rs1 above
            result_ex == 32'hDEADBEEF;
        });
        seq.start(env.ds_agent.sqr);

        #100ns;
        phase.drop_objection(this);
    endtask

endclass : decode_stage_corner_test


// -------------------------------------------------------------------
// rtype_illegal_fn7_test - R-TYPE, fn_3=101 (FUNCT3_5), illegal fn_7
// (not FUNCT7_NORMAL/MEXT/ALT). Closes ControlUnit branch/cond gap on
// the FUNCT3_5 fn_7 "else" arm - the only R-TYPE fn_3 case with 3
// explicit fn_7 checks, so its else needs a 4th, genuinely illegal
// fn_7 value that random stimulus rarely hits.
// -------------------------------------------------------------------
class decode_stage_rtype_illegal_fn7_test extends decode_stage_base_test;
    `uvm_component_utils(decode_stage_rtype_illegal_fn7_test)

    function new(string name = "decode_stage_rtype_illegal_fn7_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        decode_stage_directed_seq seq;
        phase.raise_objection(this);

        // R-type, fn3=101 (FUNCT3_5), fn7=1111111 (illegal - not NORMAL/MEXT/ALT)
        // opcode=0110011 rd=0 fn3=101 rs1=0 rs2=0 fn7=1111111
        seq = decode_stage_directed_seq::type_id::create("seq");
        assert(seq.randomize() with {
            instr_out == 32'hFE005033;
            reg_wr_ie == 1'b0;
            result_ex == 32'h0;
            rd_ie     == 5'd0;
        });
        seq.start(env.ds_agent.sqr);

        #100ns;
        phase.drop_objection(this);
    endtask

endclass : decode_stage_rtype_illegal_fn7_test


// -------------------------------------------------------------------
// remaining_default_test - closes the remaining genuinely-reachable
// "default:"/else branches:
//   - LOAD  fn_3=011 (illegal load size)      -> default
//   - STORE fn_3=011 (illegal store size)     -> default
//   - BRANCH fn_3=010 (reserved)              -> default
//   - SYSTEM fn_3=100 (reserved/illegal)      -> MISSING_ELSE arm
//   - I-TYPE fn_3=101 (FUNCT3_5), illegal fn_7 (not NORMAL/ALT) -> else
// These use unlisted-but-legal-width fn_3/fn_7 values, unlike the
// R-TYPE/I-TYPE outer case(fn_3) MISSING_DEFAULTs which are fully
// enumerated (0-7) and structurally unreachable via legal stimulus
// (see justified_exclusions.el).
// -------------------------------------------------------------------
class decode_stage_remaining_default_test extends decode_stage_base_test;
    `uvm_component_utils(decode_stage_remaining_default_test)

    function new(string name = "decode_stage_remaining_default_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        decode_stage_directed_seq seq;
        phase.raise_objection(this);

        // LOAD, fn_3=011 (illegal load size) -> default
        seq = decode_stage_directed_seq::type_id::create("seq_load");
        assert(seq.randomize() with {
            instr_out == 32'h00003003;
            reg_wr_ie == 1'b0; result_ex == 32'h0; rd_ie == 5'd0;
        });
        seq.start(env.ds_agent.sqr);
        #20ns;

        // STORE, fn_3=011 (illegal store size) -> default
        seq = decode_stage_directed_seq::type_id::create("seq_store");
        assert(seq.randomize() with {
            instr_out == 32'h00003023;
            reg_wr_ie == 1'b0; result_ex == 32'h0; rd_ie == 5'd0;
        });
        seq.start(env.ds_agent.sqr);
        #20ns;

        // BRANCH, fn_3=010 (reserved) -> default
        seq = decode_stage_directed_seq::type_id::create("seq_branch");
        assert(seq.randomize() with {
            instr_out == 32'h00002063;
            reg_wr_ie == 1'b0; result_ex == 32'h0; rd_ie == 5'd0;
        });
        seq.start(env.ds_agent.sqr);
        #20ns;

        // SYSTEM, fn_3=100 (reserved/illegal) -> MISSING_ELSE arm
        seq = decode_stage_directed_seq::type_id::create("seq_system");
        assert(seq.randomize() with {
            instr_out == 32'h00004073;
            reg_wr_ie == 1'b0; result_ex == 32'h0; rd_ie == 5'd0;
        });
        seq.start(env.ds_agent.sqr);
        #20ns;

        // I-TYPE, fn_3=101 (FUNCT3_5), fn7=1111111 (illegal - not NORMAL/ALT)
        seq = decode_stage_directed_seq::type_id::create("seq_itype_fn7");
        assert(seq.randomize() with {
            instr_out == 32'hFE00D013;
            reg_wr_ie == 1'b0; result_ex == 32'h0; rd_ie == 5'd0;
        });
        seq.start(env.ds_agent.sqr);
        #20ns;

        phase.drop_objection(this);
    endtask

endclass : decode_stage_remaining_default_test


// -------------------------------------------------------------------
// force_jalr_illegal_fn3_test - diagnostic only, NOT part of the
// regular regression. Directly forces op_code/fn_3 on u_ControlUnit
// to prove/disprove whether op_code==JALR && fn_3!=0 is reachable
// through this port pairing, bypassing InstructionDecoder entirely.
// -------------------------------------------------------------------
class force_jalr_illegal_fn3_test extends decode_stage_base_test;
    `uvm_component_utils(force_jalr_illegal_fn3_test)

    function new(string name = "force_jalr_illegal_fn3_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        #10ns;
        void'(uvm_hdl_force("tb_top.dut.u_ControlUnit.op_code", 7'b1100111)); // OPCODE_JALR
        void'(uvm_hdl_force("tb_top.dut.u_ControlUnit.fn_3", 3'b001));
        #10ns;
        void'(uvm_hdl_force("tb_top.dut.u_ControlUnit.fn_3", 3'b010));
        #10ns;
        void'(uvm_hdl_force("tb_top.dut.u_ControlUnit.fn_3", 3'b011));
        #10ns;
        void'(uvm_hdl_force("tb_top.dut.u_ControlUnit.fn_3", 3'b100));
        #10ns;
        void'(uvm_hdl_force("tb_top.dut.u_ControlUnit.fn_3", 3'b101));
        #10ns;
        void'(uvm_hdl_force("tb_top.dut.u_ControlUnit.fn_3", 3'b110));
        #10ns;
        void'(uvm_hdl_force("tb_top.dut.u_ControlUnit.fn_3", 3'b111));
        #10ns;
        void'(uvm_hdl_release("tb_top.dut.u_ControlUnit.op_code"));
        void'(uvm_hdl_release("tb_top.dut.u_ControlUnit.fn_3"));
        #10ns;

        phase.drop_objection(this);
    endtask

endclass : force_jalr_illegal_fn3_test
