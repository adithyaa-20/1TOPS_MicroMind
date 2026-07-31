`ifndef LSBCLEAR_TEST_SV
`define LSBCLEAR_TEST_SV

class LsbClear_base_test #(parameter WIDTH = 32) extends uvm_test;
    `uvm_component_param_utils(LsbClear_base_test #(WIDTH))
    LsbClear_env #(WIDTH) env;
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = LsbClear_env #(WIDTH)::type_id::create("env", this);
    endfunction
    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction
endclass

class LsbClear_test_base #(parameter WIDTH = 32) extends LsbClear_base_test #(WIDTH);
    `uvm_component_param_utils(LsbClear_test_base #(WIDTH))
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        LsbClear_toggle_seq       #(WIDTH) tog_seq;
        LsbClear_directed_lsb_seq #(WIDTH) lsb_seq;
        LsbClear_non_jalr_seq     #(WIDTH) non_jalr_seq;
        LsbClear_corner_seq       #(WIDTH) corner_seq;
        LsbClear_rand_seq         #(WIDTH) rand_seq;
        phase.raise_objection(this);
        tog_seq       = LsbClear_toggle_seq       #(WIDTH)::type_id::create("tog_seq");
        tog_seq.start(env.agent.seqr);
        lsb_seq       = LsbClear_directed_lsb_seq #(WIDTH)::type_id::create("lsb_seq");
        lsb_seq.start(env.agent.seqr);
        non_jalr_seq  = LsbClear_non_jalr_seq     #(WIDTH)::type_id::create("non_jalr_seq");
        non_jalr_seq.start(env.agent.seqr);
        corner_seq    = LsbClear_corner_seq       #(WIDTH)::type_id::create("corner_seq");
        corner_seq.start(env.agent.seqr);
        rand_seq      = LsbClear_rand_seq         #(WIDTH)::type_id::create("rand_seq");
        rand_seq.start(env.agent.seqr);
        phase.drop_objection(this);
    endtask
endclass

class LsbClear_test extends LsbClear_test_base #(32);
    `uvm_component_utils(LsbClear_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
endclass

class LsbClear_rand_test extends LsbClear_base_test #(32);
    `uvm_component_utils(LsbClear_rand_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        LsbClear_rand_seq #(32) seq;
        phase.raise_objection(this);
        seq = LsbClear_rand_seq #(32)::type_id::create("seq");
        seq.start(env.agent.seqr);
        phase.drop_objection(this);
    endtask
endclass

`endif
