`ifndef INSTRUCTIONDECODER_TEST_SV
`define INSTRUCTIONDECODER_TEST_SV

//=============================================================================
// Base test
//=============================================================================
class InstructionDecoder_base_test extends uvm_test;
    `uvm_component_utils(InstructionDecoder_base_test)

    InstructionDecoder_env env;

    function new(string name = "InstructionDecoder_base_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = InstructionDecoder_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_sequences(phase);
        #10;
        phase.drop_objection(this);
    endtask

    virtual task run_sequences(uvm_phase phase);
    endtask

endclass : InstructionDecoder_base_test

//=============================================================================
// Test 1: Random stimulus — broad coverage sweep
//=============================================================================
class InstructionDecoder_rand_test extends InstructionDecoder_base_test;
    `uvm_component_utils(InstructionDecoder_rand_test)

    function new(string name = "InstructionDecoder_rand_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_sequences(uvm_phase phase);
        InstructionDecoder_rand_seq seq;
        seq = InstructionDecoder_rand_seq::type_id::create("seq");
        seq.num_txns = 1000;
        seq.start(env.agent.sequencer);
    endtask

endclass : InstructionDecoder_rand_test

//=============================================================================
// Test 2: Directed — all instruction types, one sequence each
//=============================================================================
class InstructionDecoder_directed_test extends InstructionDecoder_base_test;
    `uvm_component_utils(InstructionDecoder_directed_test)

    function new(string name = "InstructionDecoder_directed_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_sequences(uvm_phase phase);
        InstructionDecoder_rtype_seq    rtype_seq;
        InstructionDecoder_itype_seq    itype_seq;
        InstructionDecoder_load_seq     load_seq;
        InstructionDecoder_store_seq    store_seq;
        InstructionDecoder_branch_seq   branch_seq;
        InstructionDecoder_upper_seq    upper_seq;
        InstructionDecoder_jal_seq      jal_seq;
        InstructionDecoder_jalr_seq     jalr_seq;
        InstructionDecoder_system_seq   system_seq;
        InstructionDecoder_illegal_op_seq illegal_seq;
        InstructionDecoder_corner_seq   corner_seq;

        rtype_seq   = InstructionDecoder_rtype_seq::type_id::create("rtype_seq");
        itype_seq   = InstructionDecoder_itype_seq::type_id::create("itype_seq");
        load_seq    = InstructionDecoder_load_seq::type_id::create("load_seq");
        store_seq   = InstructionDecoder_store_seq::type_id::create("store_seq");
        branch_seq  = InstructionDecoder_branch_seq::type_id::create("branch_seq");
        upper_seq   = InstructionDecoder_upper_seq::type_id::create("upper_seq");
        jal_seq     = InstructionDecoder_jal_seq::type_id::create("jal_seq");
        jalr_seq    = InstructionDecoder_jalr_seq::type_id::create("jalr_seq");
        system_seq  = InstructionDecoder_system_seq::type_id::create("system_seq");
        illegal_seq = InstructionDecoder_illegal_op_seq::type_id::create("illegal_seq");
        corner_seq  = InstructionDecoder_corner_seq::type_id::create("corner_seq");

        rtype_seq.start(env.agent.sequencer);
        itype_seq.start(env.agent.sequencer);
        load_seq.start(env.agent.sequencer);
        store_seq.start(env.agent.sequencer);
        branch_seq.start(env.agent.sequencer);
        upper_seq.start(env.agent.sequencer);
        jal_seq.start(env.agent.sequencer);
        jalr_seq.start(env.agent.sequencer);
        system_seq.start(env.agent.sequencer);
        illegal_seq.start(env.agent.sequencer);
        corner_seq.start(env.agent.sequencer);
    endtask

endclass : InstructionDecoder_directed_test

//=============================================================================
// Test 3: Full test — directed + random for coverage closure
//=============================================================================
class InstructionDecoder_full_test extends InstructionDecoder_base_test;
    `uvm_component_utils(InstructionDecoder_full_test)

    function new(string name = "InstructionDecoder_full_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_sequences(uvm_phase phase);
        // --- Directed pass first ---
        begin
            InstructionDecoder_rtype_seq    rtype_seq;
            InstructionDecoder_itype_seq    itype_seq;
            InstructionDecoder_load_seq     load_seq;
            InstructionDecoder_store_seq    store_seq;
            InstructionDecoder_branch_seq   branch_seq;
            InstructionDecoder_upper_seq    upper_seq;
            InstructionDecoder_jal_seq      jal_seq;
            InstructionDecoder_jalr_seq     jalr_seq;
            InstructionDecoder_system_seq   system_seq;
            InstructionDecoder_illegal_op_seq illegal_seq;
            InstructionDecoder_corner_seq   corner_seq;

            rtype_seq   = InstructionDecoder_rtype_seq::type_id::create("rtype_seq");
            itype_seq   = InstructionDecoder_itype_seq::type_id::create("itype_seq");
            load_seq    = InstructionDecoder_load_seq::type_id::create("load_seq");
            store_seq   = InstructionDecoder_store_seq::type_id::create("store_seq");
            branch_seq  = InstructionDecoder_branch_seq::type_id::create("branch_seq");
            upper_seq   = InstructionDecoder_upper_seq::type_id::create("upper_seq");
            jal_seq     = InstructionDecoder_jal_seq::type_id::create("jal_seq");
            jalr_seq    = InstructionDecoder_jalr_seq::type_id::create("jalr_seq");
            system_seq  = InstructionDecoder_system_seq::type_id::create("system_seq");
            illegal_seq = InstructionDecoder_illegal_op_seq::type_id::create("illegal_seq");
            corner_seq  = InstructionDecoder_corner_seq::type_id::create("corner_seq");

            rtype_seq.start(env.agent.sequencer);
            itype_seq.start(env.agent.sequencer);
            load_seq.start(env.agent.sequencer);
            store_seq.start(env.agent.sequencer);
            branch_seq.start(env.agent.sequencer);
            upper_seq.start(env.agent.sequencer);
            jal_seq.start(env.agent.sequencer);
            jalr_seq.start(env.agent.sequencer);
            system_seq.start(env.agent.sequencer);
            illegal_seq.start(env.agent.sequencer);
            corner_seq.start(env.agent.sequencer);
        end

        // --- Random pass for remaining bins ---
        begin
            InstructionDecoder_rand_seq rand_seq;
            rand_seq = InstructionDecoder_rand_seq::type_id::create("rand_seq");
            rand_seq.num_txns = 2000;
            rand_seq.start(env.agent.sequencer);
        end
    endtask

endclass : InstructionDecoder_full_test

`endif // INSTRUCTIONDECODER_TEST_SV
