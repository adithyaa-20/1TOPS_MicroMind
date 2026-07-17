//==========================================================================
// decode_stage_missing_instr_test.sv
// Targets the specific cover points that showed 0 matches across all 5
// prior test runs: C04_U_LUI_SEEN, C05_U_AUIPC_SEEN, C06_J_TYPE_SEEN,
// C07_JALR_SEEN (extend_unit_assertions.sv) and C04_MEXT_SEEN,
// C05_JAL_SEEN, C06_JALR_FN3_0_SEEN, C07_LUI_SEEN, C08_AUIPC_SEEN
// (ControlUnit_assertion.sv).
//
// Append this class into Decode_stage_test.sv (or `include this file
// separately in Decode_stage_pkg.sv, positioned after decode_stage_seq.sv
// and before decode_stage_env.sv, same as the other test classes).
//==========================================================================

class decode_stage_missing_instr_test extends decode_stage_base_test;
    `uvm_component_utils(decode_stage_missing_instr_test)

    function new(string name = "decode_stage_missing_instr_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        decode_stage_directed_seq seq;
        phase.raise_objection(this);

        // ---------------------------------------------------------
        // LUI x1, 0x12345   (U-type, opcode=0110111)
        // imm[31:12]=0x12345, rd=x1
        // Targets: C04_U_LUI_SEEN, C07_LUI_SEEN
        // ---------------------------------------------------------
        seq = decode_stage_directed_seq::type_id::create("seq_lui");
        assert(seq.randomize() with {
            instr_out == 32'h123450B7;
            reg_wr_ie == 1'b0; result_ex == 32'h0; rd_ie == 5'd0;
        });
        seq.start(env.ds_agent.sqr);
        #20ns;

        // ---------------------------------------------------------
        // AUIPC x1, 0x12345  (U-type, opcode=0010111)
        // Targets: C05_U_AUIPC_SEEN, C08_AUIPC_SEEN
        // ---------------------------------------------------------
        seq = decode_stage_directed_seq::type_id::create("seq_auipc");
        assert(seq.randomize() with {
            instr_out == 32'h12345097;
            reg_wr_ie == 1'b0; result_ex == 32'h0; rd_ie == 5'd0;
        });
        seq.start(env.ds_agent.sqr);
        #20ns;

        // ---------------------------------------------------------
        // JAL x1, +4   (J-type, opcode=1101111)
        // rd=x1, offset=+4 bytes
        // Targets: C06_J_TYPE_SEEN, C05_JAL_SEEN
        // ---------------------------------------------------------
        seq = decode_stage_directed_seq::type_id::create("seq_jal");
        assert(seq.randomize() with {
            instr_out == 32'h004000EF;
            reg_wr_ie == 1'b0; result_ex == 32'h0; rd_ie == 5'd0;
        });
        seq.start(env.ds_agent.sqr);
        #20ns;

        // ---------------------------------------------------------
        // JALR x1, 4(x1)   (I-type, opcode=1100111, funct3=000)
        // rd=x1, rs1=x1, imm=4
        // Targets: C07_JALR_SEEN, C06_JALR_FN3_0_SEEN
        // ---------------------------------------------------------
        seq = decode_stage_directed_seq::type_id::create("seq_jalr");
        assert(seq.randomize() with {
            instr_out == 32'h004080E7;
            reg_wr_ie == 1'b0; result_ex == 32'h0; rd_ie == 5'd0;
        });
        seq.start(env.ds_agent.sqr);
        #20ns;

        // ---------------------------------------------------------
        // MUL x1, x1, x2   (R-type, opcode=0110011, funct3=000, funct7=0000001)
        // M-extension - same encoding as "add x1,x1,x2" (32'h002080B3)
        // with funct7 changed from 0000000 to 0000001
        // Targets: C04_MEXT_SEEN
        // ---------------------------------------------------------
        seq = decode_stage_directed_seq::type_id::create("seq_mul");
        assert(seq.randomize() with {
            instr_out == 32'h022080B3;
            reg_wr_ie == 1'b0; result_ex == 32'h0; rd_ie == 5'd0;
        });
        seq.start(env.ds_agent.sqr);
        #20ns;

        phase.drop_objection(this);
    endtask

endclass : decode_stage_missing_instr_test
