`ifndef INSTRUCTIONDECODER_TEST_SV
`define INSTRUCTIONDECODER_TEST_SV

class InstructionDecoder_test extends uvm_test;

    `uvm_component_utils(InstructionDecoder_test)

    InstructionDecoder_env env;

    function new(string name = "InstructionDecoder_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = InstructionDecoder_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        InstructionDecoder_reset_seq    reset_seq;
        InstructionDecoder_directed_seq directed_seq;
        InstructionDecoder_random_seq   random_seq;

        phase.raise_objection(this);

        reset_seq = InstructionDecoder_reset_seq::type_id::create("reset_seq");
        reset_seq.start(env.agent.sequencer);

        directed_seq = InstructionDecoder_directed_seq::type_id::create("directed_seq");
        directed_seq.start(env.agent.sequencer);

        random_seq = InstructionDecoder_random_seq::type_id::create("random_seq");
        random_seq.num_txns = 300;
        random_seq.start(env.agent.sequencer);

        phase.drop_objection(this);
    endtask

    function void report_phase(uvm_phase phase);
        uvm_report_server svr;
        super.report_phase(phase);
        svr = uvm_report_server::get_server();
        if (svr.get_severity_count(UVM_ERROR) > 0)
            `uvm_info("TEST_RESULT", "TEST FAILED", UVM_NONE)
        else
            `uvm_info("TEST_RESULT", "TEST PASSED", UVM_NONE)
    endfunction

endclass



// ===================== ADDED TESTS =====================

`define DEC_ADDED_TEST(TNAME, SEQT) \
class TNAME extends InstructionDecoder_test; \
    `uvm_component_utils(TNAME) \
    function new(string name = `"TNAME`", uvm_component parent = null); \
        super.new(name, parent); \
    endfunction \
    task run_phase(uvm_phase phase); \
        InstructionDecoder_reset_seq reset_seq; \
        SEQT s; \
        phase.raise_objection(this); \
        reset_seq = InstructionDecoder_reset_seq::type_id::create("reset_seq"); \
        reset_seq.start(env.agent.sequencer); \
        s = SEQT::type_id::create("s"); \
        s.start(env.agent.sequencer); \
        phase.drop_objection(this); \
    endtask \
endclass

`DEC_ADDED_TEST(InstructionDecoder_walk1_test,    InstructionDecoder_walk1_seq)
`DEC_ADDED_TEST(InstructionDecoder_walk0_test,    InstructionDecoder_walk0_seq)
`DEC_ADDED_TEST(InstructionDecoder_regsweep_test, InstructionDecoder_regsweep_seq)
`DEC_ADDED_TEST(InstructionDecoder_funct_test,    InstructionDecoder_funct_seq)
`DEC_ADDED_TEST(InstructionDecoder_syscsr_test,   InstructionDecoder_syscsr_seq)
`DEC_ADDED_TEST(InstructionDecoder_opsweep_test,  InstructionDecoder_opsweep_seq)
`DEC_ADDED_TEST(InstructionDecoder_isa_test,      InstructionDecoder_isa_seq)
`DEC_ADDED_TEST(InstructionDecoder_randfull_test, InstructionDecoder_randfull_seq)
`undef DEC_ADDED_TEST

// all added tests in one run
class InstructionDecoder_added_full_test extends InstructionDecoder_test;
    `uvm_component_utils(InstructionDecoder_added_full_test)
    function new(string name = "InstructionDecoder_added_full_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        InstructionDecoder_reset_seq   reset_seq;
        InstructionDecoder_walk1_seq    s1;
        InstructionDecoder_walk0_seq    s2;
        InstructionDecoder_regsweep_seq s3;
        InstructionDecoder_funct_seq    s4;
        InstructionDecoder_syscsr_seq   s5;
        InstructionDecoder_opsweep_seq  s6;
        InstructionDecoder_isa_seq      s7;
        InstructionDecoder_randfull_seq s8;
        phase.raise_objection(this);
        reset_seq = InstructionDecoder_reset_seq::type_id::create("reset_seq");
        reset_seq.start(env.agent.sequencer);
        s1 = InstructionDecoder_walk1_seq::type_id::create("s1");    s1.start(env.agent.sequencer);
        s2 = InstructionDecoder_walk0_seq::type_id::create("s2");    s2.start(env.agent.sequencer);
        s3 = InstructionDecoder_regsweep_seq::type_id::create("s3"); s3.start(env.agent.sequencer);
        s4 = InstructionDecoder_funct_seq::type_id::create("s4");    s4.start(env.agent.sequencer);
        s5 = InstructionDecoder_syscsr_seq::type_id::create("s5");   s5.start(env.agent.sequencer);
        s6 = InstructionDecoder_opsweep_seq::type_id::create("s6");  s6.start(env.agent.sequencer);
        s7 = InstructionDecoder_isa_seq::type_id::create("s7");      s7.start(env.agent.sequencer);
        s8 = InstructionDecoder_randfull_seq::type_id::create("s8"); s8.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask
endclass

`endif
