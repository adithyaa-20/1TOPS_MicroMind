`ifndef INST_DECODER_TEST_SV
`define INST_DECODER_TEST_SV
 
// ============================================================
// FILE    : inst_decoder_test.sv
// PROJECT : RISC-V RV32IM 3-Stage Pipeline
// PURPOSE : All UVM tests for inst_decoder block
//
//   inst_decoder_directed_test — TC01–TC14 (sanity + directed)
//   inst_decoder_rand_test     — TC15–TC16 (random)
//   inst_decoder_crv_test      — TC17–TC20 (constrained random)
//   inst_decoder_corner_test   — TC21–TC26 (corner cases)
//   inst_decoder_error_test    — TC27–TC29 (illegal/error)
//   inst_decoder_stress_test   — TC30–TC32 (stress)
//   inst_decoder_full_test     — ALL TC01–TC32 in sequence
// ============================================================
 
// ============================================================
// DIRECTED TEST — TC01–TC14
// ============================================================
class inst_decoder_directed_test extends riscv_base_test #(inst_decoder_env);
 
    `uvm_component_utils(inst_decoder_directed_test)
 
    function new(string name = "inst_decoder_directed_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    task run_phase(uvm_phase phase);
        inst_decoder_directed_seq seq;
        seq = inst_decoder_directed_seq::type_id::create("seq");
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
 
endclass : inst_decoder_directed_test
 
 
// ============================================================
// RANDOM TEST — TC15–TC16
// ============================================================
class inst_decoder_rand_test extends riscv_base_test #(inst_decoder_env);
 
    `uvm_component_utils(inst_decoder_rand_test)
 
    function new(string name = "inst_decoder_rand_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    task run_phase(uvm_phase phase);
        inst_decoder_rand_seq seq;
        seq = inst_decoder_rand_seq::type_id::create("seq");
        seq.num_txns = 10000;
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
 
endclass : inst_decoder_rand_test
 
 
// ============================================================
// CONSTRAINED RANDOM TEST — TC17–TC20
// ============================================================
class inst_decoder_crv_test extends riscv_base_test #(inst_decoder_env);
 
    `uvm_component_utils(inst_decoder_crv_test)
 
    function new(string name = "inst_decoder_crv_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    task run_phase(uvm_phase phase);
        inst_decoder_crv_seq seq;
        seq = inst_decoder_crv_seq::type_id::create("seq");
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
 
endclass : inst_decoder_crv_test
 
 
// ============================================================
// CORNER CASE TEST — TC21–TC26
// ============================================================
class inst_decoder_corner_test extends riscv_base_test #(inst_decoder_env);
 
    `uvm_component_utils(inst_decoder_corner_test)
 
    function new(string name = "inst_decoder_corner_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    task run_phase(uvm_phase phase);
        inst_decoder_corner_seq seq;
        seq = inst_decoder_corner_seq::type_id::create("seq");
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
 
endclass : inst_decoder_corner_test
 
 
// ============================================================
// ERROR / ILLEGAL TEST — TC27–TC29
// ============================================================
class inst_decoder_error_test extends riscv_base_test #(inst_decoder_env);
 
    `uvm_component_utils(inst_decoder_error_test)
 
    function new(string name = "inst_decoder_error_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    task run_phase(uvm_phase phase);
        inst_decoder_error_seq seq;
        seq = inst_decoder_error_seq::type_id::create("seq");
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
 
endclass : inst_decoder_error_test
 
 
// ============================================================
// STRESS TEST — TC30–TC32
// ============================================================
class inst_decoder_stress_test extends riscv_base_test #(inst_decoder_env);
 
    `uvm_component_utils(inst_decoder_stress_test)
 
    function new(string name = "inst_decoder_stress_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    task run_phase(uvm_phase phase);
        inst_decoder_stress_seq seq;
        seq = inst_decoder_stress_seq::type_id::create("seq");
        phase.raise_objection(this);
            seq.start(env.agt.sqr);
        phase.drop_objection(this);
    endtask
 
endclass : inst_decoder_stress_test
 
 
// ============================================================
// FULL TEST — ALL TC01–TC32 in verif plan order
// ============================================================
class inst_decoder_full_test extends riscv_base_test #(inst_decoder_env);
 
    `uvm_component_utils(inst_decoder_full_test)
 
    function new(string name = "inst_decoder_full_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction
 
    task run_phase(uvm_phase phase);
        inst_decoder_directed_seq d_seq;
        inst_decoder_rand_seq     r_seq;
        inst_decoder_crv_seq      c_seq;
        inst_decoder_corner_seq   co_seq;
        inst_decoder_error_seq    e_seq;
        inst_decoder_stress_seq   s_seq;
 
        phase.raise_objection(this);
 
        `uvm_info("DEC_FULL","=== TC01-TC14: Directed ===", UVM_LOW)
        d_seq = inst_decoder_directed_seq::type_id::create("d_seq");
        d_seq.start(env.agt.sqr);
 
        `uvm_info("DEC_FULL","=== TC15-TC16: Random ===", UVM_LOW)
        r_seq = inst_decoder_rand_seq::type_id::create("r_seq");
        r_seq.num_txns = 10000;
        r_seq.start(env.agt.sqr);
 
        `uvm_info("DEC_FULL","=== TC17-TC20: Constrained Random ===", UVM_LOW)
        c_seq = inst_decoder_crv_seq::type_id::create("c_seq");
        c_seq.start(env.agt.sqr);
 
        `uvm_info("DEC_FULL","=== TC21-TC26: Corner Cases ===", UVM_LOW)
        co_seq = inst_decoder_corner_seq::type_id::create("co_seq");
        co_seq.start(env.agt.sqr);
 
        `uvm_info("DEC_FULL","=== TC27-TC29: Error/Illegal ===", UVM_LOW)
        e_seq = inst_decoder_error_seq::type_id::create("e_seq");
        e_seq.start(env.agt.sqr);
 
        `uvm_info("DEC_FULL","=== TC30-TC32: Stress ===", UVM_LOW)
        s_seq = inst_decoder_stress_seq::type_id::create("s_seq");
        s_seq.start(env.agt.sqr);
 
        phase.drop_objection(this);
    endtask
 
endclass : inst_decoder_full_test
 
`endif // INST_DECODER_TEST_SV
