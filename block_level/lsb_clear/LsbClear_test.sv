`ifndef LSBCLEAR_TEST_SV
`define LSBCLEAR_TEST_SV

// ─── Base test ────────────────────────────────────────────────────────────────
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

// ─── Full test — runs all sequences for maximum coverage ─────────────────────
class LsbClear_test #(parameter WIDTH = 32) extends LsbClear_base_test #(WIDTH);
    `uvm_component_param_utils(LsbClear_test #(WIDTH))

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        LsbClear_rand_seq        #(WIDTH) rand_seq;
        LsbClear_directed_lsb_seq #(WIDTH) lsb_seq;
        LsbClear_toggle_seq      #(WIDTH) tog_seq;
        LsbClear_corner_seq      #(WIDTH) corner_seq;

        phase.raise_objection(this);

        // 1. Toggle sequence first — ensures 0→1 and 1→0 on every bit
        tog_seq = LsbClear_toggle_seq #(WIDTH)::type_id::create("tog_seq");
        tog_seq.start(env.agent.seqr);

        // 2. All four LSB patterns — hits cond/branch/assert bins
        lsb_seq = LsbClear_directed_lsb_seq #(WIDTH)::type_id::create("lsb_seq");
        lsb_seq.start(env.agent.seqr);

        // 3. Corner cases
        corner_seq = LsbClear_corner_seq #(WIDTH)::type_id::create("corner_seq");
        corner_seq.start(env.agent.seqr);

        // 4. Random for remaining coverage closure
        rand_seq = LsbClear_rand_seq #(WIDTH)::type_id::create("rand_seq");
        rand_seq.start(env.agent.seqr);

        phase.drop_objection(this);
    endtask
endclass

// ─── Rand-only test ───────────────────────────────────────────────────────────
class LsbClear_rand_test #(parameter WIDTH = 32) extends LsbClear_base_test #(WIDTH);
    `uvm_component_param_utils(LsbClear_rand_test #(WIDTH))

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        LsbClear_rand_seq #(WIDTH) seq;
        phase.raise_objection(this);
        seq = LsbClear_rand_seq #(WIDTH)::type_id::create("seq");
        seq.start(env.agent.seqr);
        phase.drop_objection(this);
    endtask
endclass

`endif
