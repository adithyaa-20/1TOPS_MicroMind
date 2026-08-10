//==========================================================================
// Decode_stage_coverage_closure_test.sv
// Runs decode_stage_coverage_closure_seq to close the remaining COND/
// BRANCH gaps in ControlUnit and InstructionDecoder identified via
// urg modinfo.txt (SUB/SLL/SLT, SRLI/SRAI, LB, illegal JALR, SYSTEM
// ECALL/CSR-reg/CSR-imm/reserved-fn3 paths).
//==========================================================================
class decode_stage_coverage_closure_test extends decode_stage_base_test; // <-- confirm base class matches Decode_stage_test.sv
    `uvm_component_utils(decode_stage_coverage_closure_test)

    function new(string name = "decode_stage_coverage_closure_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
    	decode_stage_coverage_closure_seq seq;
    	close_slt_xor_mext_seq seq2;
    	phase.raise_objection(this);

    	seq = decode_stage_coverage_closure_seq::type_id::create("seq");
    	seq.start(env.ds_agent.sqr);

    	seq2 = close_slt_xor_mext_seq::type_id::create("seq2");
    	seq2.start(env.ds_agent.sqr);

    	phase.drop_objection(this);
    endtask

endclass : decode_stage_coverage_closure_test
