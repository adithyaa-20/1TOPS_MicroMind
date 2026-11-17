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

`endif
