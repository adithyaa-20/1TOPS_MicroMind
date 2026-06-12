`ifndef ALUUNIT_TEST_SV
`define ALUUNIT_TEST_SV

// ─────────────────────────────────────────────────────────────────────────────
//  Base test
// ─────────────────────────────────────────────────────────────────────────────
class AluUnit_base_test extends uvm_test;
    `uvm_component_utils(AluUnit_base_test)

    AluUnit_env env;

    function new(string name = "AluUnit_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = AluUnit_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        run_test_body();
        #100;
        phase.drop_objection(this);
    endtask

    virtual task run_test_body();
        `uvm_fatal("TEST", "run_test_body() not overridden")
    endtask
endclass

// ─────────────────────────────────────────────────────────────────────────────
//  Random test  (default)
// ─────────────────────────────────────────────────────────────────────────────
class AluUnit_rand_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_rand_test)

    function new(string name = "AluUnit_rand_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_seq seq;
        seq = AluUnit_seq::type_id::create("seq");
        seq.num_transactions = 200;
        seq.start(env.agent.seqr);
    endtask
endclass

// ─────────────────────────────────────────────────────────────────────────────
//  R-Type directed test
// ─────────────────────────────────────────────────────────────────────────────
class AluUnit_rtype_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_rtype_test)

    function new(string name = "AluUnit_rtype_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_rtype_seq seq;
        seq = AluUnit_rtype_seq::type_id::create("seq");
        seq.start(env.agent.seqr);
    endtask
endclass

// ─────────────────────────────────────────────────────────────────────────────
//  Branch directed test
// ─────────────────────────────────────────────────────────────────────────────
class AluUnit_branch_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_branch_test)

    function new(string name = "AluUnit_branch_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_branch_seq seq;
        seq = AluUnit_branch_seq::type_id::create("seq");
        seq.start(env.agent.seqr);
    endtask
endclass

// ─────────────────────────────────────────────────────────────────────────────
//  Corner-case test
// ─────────────────────────────────────────────────────────────────────────────
class AluUnit_corner_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_corner_test)

    function new(string name = "AluUnit_corner_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_corner_seq seq;
        seq = AluUnit_corner_seq::type_id::create("seq");
        seq.start(env.agent.seqr);
    endtask
endclass

// ─────────────────────────────────────────────────────────────────────────────
//  Full regression test  (all sequences in order)
// ─────────────────────────────────────────────────────────────────────────────
class AluUnit_full_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_full_test)

    function new(string name = "AluUnit_full_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_rtype_seq   s1 = AluUnit_rtype_seq ::type_id::create("s1");
        AluUnit_branch_seq  s2 = AluUnit_branch_seq::type_id::create("s2");
        AluUnit_corner_seq  s3 = AluUnit_corner_seq::type_id::create("s3");
        AluUnit_seq         s4 = AluUnit_seq       ::type_id::create("s4");

        s4.num_transactions = 500;

        s1.start(env.agent.seqr);  // all R-type opcodes
        s2.start(env.agent.seqr);  // all 6 branch opcodes × taken + not_taken
        s3.start(env.agent.seqr);  // corner cases
        s4.start(env.agent.seqr);  // 500 random to fill cp_d1/cp_d2/cp_result_zero
    endtask
endclass

`endif // ALUUNIT_TEST_SV
