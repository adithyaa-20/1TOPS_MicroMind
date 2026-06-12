`ifndef RESULTMUX_TEST_SV
`define RESULTMUX_TEST_SV

class ResultMux_test extends uvm_test;
    `uvm_component_utils(ResultMux_test)

    ResultMux_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = ResultMux_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        ResultMux_directed_seq directed_seq;
        ResultMux_random_seq   random_seq;
        ResultMux_default_seq  default_seq;

        phase.raise_objection(this);

        // 1. Directed: hit every result_src bin with corner values first
        directed_seq = ResultMux_directed_seq::type_id::create("directed_seq");
        directed_seq.start(env.agent.sequencer);

        // 2. Random: bulk coverage
        random_seq = ResultMux_random_seq::type_id::create("random_seq");
        random_seq.num_transactions = 300;
        random_seq.start(env.agent.sequencer);

        // 3. Default-case: extra hits on 3'b111 bin
        default_seq = ResultMux_default_seq::type_id::create("default_seq");
        default_seq.start(env.agent.sequencer);

        phase.drop_objection(this);
    endtask
endclass

`endif
