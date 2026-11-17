`ifndef ALUUNIT_TEST_SV
`define ALUUNIT_TEST_SV

// ---------------------------------------------------------------------------
//  Base test
// ---------------------------------------------------------------------------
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

// ---------------------------------------------------------------------------
//  Sanity test: every defined opcode once (43)
// ---------------------------------------------------------------------------
class AluUnit_sanity_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_sanity_test)

    function new(string name = "AluUnit_sanity_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_sanity_seq s;
        s = AluUnit_sanity_seq::type_id::create("s");
        s.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Random test (5,000 transactions)
// ---------------------------------------------------------------------------
class AluUnit_rand_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_rand_test)

    function new(string name = "AluUnit_rand_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_seq s;
        s = AluUnit_seq::type_id::create("s");
        s.num_transactions = 5000;
        s.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  R-type directed test (500)
// ---------------------------------------------------------------------------
class AluUnit_rtype_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_rtype_test)

    function new(string name = "AluUnit_rtype_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_rtype_seq s;
        s = AluUnit_rtype_seq::type_id::create("s");
        s.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Branch test: 12 directed + 1,200 biased random on opcodes 28..33 (1,212)
// ---------------------------------------------------------------------------
class AluUnit_branch_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_branch_test)

    function new(string name = "AluUnit_branch_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_branch_seq s1;
        AluUnit_biased_seq s2;
        s1 = AluUnit_branch_seq::type_id::create("s1");
        s2 = AluUnit_biased_seq::type_id::create("s2");
        s2.op_lo            = 28;
        s2.op_hi            = 33;
        s2.num_transactions = 1200;
        s1.start(env.agent.seqr);
        s2.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Corner-case test (47)
// ---------------------------------------------------------------------------
class AluUnit_corner_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_corner_test)

    function new(string name = "AluUnit_corner_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_corner_seq s;
        s = AluUnit_corner_seq::type_id::create("s");
        s.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Kogge-Stone adder + compare directed test (2,209)
// ---------------------------------------------------------------------------
class AluUnit_ks_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_ks_test)

    function new(string name = "AluUnit_ks_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_adder_seq s1;
        AluUnit_cmp_seq   s2;
        s1 = AluUnit_adder_seq::type_id::create("s1");
        s2 = AluUnit_cmp_seq::type_id::create("s2");
        s1.start(env.agent.seqr);
        s2.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Shift test: all shift amounts, upper-bit masking (960)
// ---------------------------------------------------------------------------
class AluUnit_shift_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_shift_test)

    function new(string name = "AluUnit_shift_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_shift_seq s;
        s = AluUnit_shift_seq::type_id::create("s");
        s.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Walking-bit test (896)
// ---------------------------------------------------------------------------
class AluUnit_walk_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_walk_test)

    function new(string name = "AluUnit_walk_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_walk_seq s;
        s = AluUnit_walk_seq::type_id::create("s");
        s.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Opcode x operand-class sweep, opcodes 0..42 (2,752)
// ---------------------------------------------------------------------------
class AluUnit_opsweep_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_opsweep_test)

    function new(string name = "AluUnit_opsweep_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_opsweep_seq s;
        s = AluUnit_opsweep_seq::type_id::create("s");
        s.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Undefined opcode sweep, opcodes 43..63 (1,344)
// ---------------------------------------------------------------------------
class AluUnit_undef_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_undef_test)

    function new(string name = "AluUnit_undef_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_undef_seq s;
        s = AluUnit_undef_seq::type_id::create("s");
        s.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  M-extension stub sweep incl. zero divisor (512)
// ---------------------------------------------------------------------------
class AluUnit_mext_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_mext_test)

    function new(string name = "AluUnit_mext_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_mext_seq s;
        s = AluUnit_mext_seq::type_id::create("s");
        s.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Biased random test (10,000 transactions)
// ---------------------------------------------------------------------------
class AluUnit_biased_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_biased_test)

    function new(string name = "AluUnit_biased_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_biased_seq s;
        s = AluUnit_biased_seq::type_id::create("s");
        s.num_transactions = 10000;
        s.start(env.agent.seqr);
    endtask
endclass

// ---------------------------------------------------------------------------
//  Full regression: all sequences in order (25,475)
// ---------------------------------------------------------------------------
class AluUnit_full_test extends AluUnit_base_test;
    `uvm_component_utils(AluUnit_full_test)

    function new(string name = "AluUnit_full_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_test_body();
        AluUnit_sanity_seq  s01;
        AluUnit_rtype_seq   s02;
        AluUnit_branch_seq  s03;
        AluUnit_biased_seq  s04;
        AluUnit_corner_seq  s05;
        AluUnit_adder_seq   s06;
        AluUnit_cmp_seq     s07;
        AluUnit_shift_seq   s08;
        AluUnit_walk_seq    s09;
        AluUnit_opsweep_seq s10;
        AluUnit_undef_seq   s11;
        AluUnit_mext_seq    s12;
        AluUnit_biased_seq  s13;
        AluUnit_seq         s14;
        s01 = AluUnit_sanity_seq ::type_id::create("s01");
        s02 = AluUnit_rtype_seq  ::type_id::create("s02");
        s03 = AluUnit_branch_seq ::type_id::create("s03");
        s04 = AluUnit_biased_seq ::type_id::create("s04");
        s05 = AluUnit_corner_seq ::type_id::create("s05");
        s06 = AluUnit_adder_seq  ::type_id::create("s06");
        s07 = AluUnit_cmp_seq    ::type_id::create("s07");
        s08 = AluUnit_shift_seq  ::type_id::create("s08");
        s09 = AluUnit_walk_seq   ::type_id::create("s09");
        s10 = AluUnit_opsweep_seq::type_id::create("s10");
        s11 = AluUnit_undef_seq  ::type_id::create("s11");
        s12 = AluUnit_mext_seq   ::type_id::create("s12");
        s13 = AluUnit_biased_seq ::type_id::create("s13");
        s14 = AluUnit_seq        ::type_id::create("s14");

        s04.op_lo            = 28;
        s04.op_hi            = 33;
        s04.num_transactions = 1200;
        s13.num_transactions = 10000;
        s14.num_transactions = 5000;

        s01.start(env.agent.seqr);
        s02.start(env.agent.seqr);
        s03.start(env.agent.seqr);
        s04.start(env.agent.seqr);
        s05.start(env.agent.seqr);
        s06.start(env.agent.seqr);
        s07.start(env.agent.seqr);
        s08.start(env.agent.seqr);
        s09.start(env.agent.seqr);
        s10.start(env.agent.seqr);
        s11.start(env.agent.seqr);
        s12.start(env.agent.seqr);
        s13.start(env.agent.seqr);
        s14.start(env.agent.seqr);
    endtask
endclass

`endif // ALUUNIT_TEST_SV
