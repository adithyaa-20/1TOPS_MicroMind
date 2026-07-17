//==========================================================================
// decode_stage_coverage_closure_seq.sv
// Directed sequence closing the 12 remaining COND/BRANCH gaps in
// ControlUnit and InstructionDecoder identified via urg modinfo.txt:
//   - R-type SUB / SLL / SLT   (fn_7 == ALT / NORMAL branches untaken)
//   - I-type SRLI / SRAI       (shift fn_7 branches untaken)
//   - Load LB                  (funct3 == 000 branch untaken)
//   - JALR illegal funct3      (else-branch untaken)
//   - SYSTEM: ECALL/EBREAK/MRET, CSR reg-source, CSR imm-source,
//             reserved funct3==100 (non-special imm)
// Adjust the base class / parameterization below to match your existing
// decode_stage_directed_seq if it differs.
//==========================================================================
class decode_stage_coverage_closure_seq extends uvm_sequence #(decode_stage_seq_item);
    `uvm_object_utils(decode_stage_coverage_closure_seq)

    function new(string name = "decode_stage_coverage_closure_seq");
        super.new(name);
    endfunction

    task body();
        decode_stage_seq_item item;

        // 1. R-type SUB   : op=RTYPE f3=000 f7=ALT(0x20)
        `uvm_do_with(item, {
            instr_out == {7'b0100000, 5'd3, 5'd2, 3'b000, 5'd1, `OPCODE_RTYPE};
        })

        // 2. R-type SLL   : op=RTYPE f3=001 f7=NORMAL(0x00)
        `uvm_do_with(item, {
            instr_out == {7'b0000000, 5'd3, 5'd2, 3'b001, 5'd1, `OPCODE_RTYPE};
        })

        // 3. R-type SLT   : op=RTYPE f3=010 f7=NORMAL(0x00)
        `uvm_do_with(item, {
            instr_out == {7'b0000000, 5'd3, 5'd2, 3'b010, 5'd1, `OPCODE_RTYPE};
        })

        // 4. I-type SRLI  : op=ITYPE f3=101 imm[11:5]=NORMAL, shamt=5
        `uvm_do_with(item, {
            instr_out == {7'b0000000, 5'd5, 5'd2, 3'b101, 5'd1, `OPCODE_ITYPE};
        })

        // 5. I-type SRAI  : op=ITYPE f3=101 imm[11:5]=ALT, shamt=5
        `uvm_do_with(item, {
            instr_out == {7'b0100000, 5'd5, 5'd2, 3'b101, 5'd1, `OPCODE_ITYPE};
        })

        // 6. Load LB      : op=LTYPE f3=000 imm=0x004
        `uvm_do_with(item, {
            instr_out == {12'h004, 5'd2, 3'b000, 5'd1, `OPCODE_LTYPE};
        })

        // 7. JALR illegal : op=JALR f3=001 (nonzero -> else-branch)
        `uvm_do_with(item, {
            instr_out == {12'h000, 5'd2, 3'b001, 5'd1, `OPCODE_JALR};
        })

        // 8. SYSTEM ECALL : op=SYSTEM f3=000 imm=0x000
        `uvm_do_with(item, {
            instr_out == {12'h000, 5'd0, 3'b000, 5'd0, `OPCODE_SYSTEM};
        })

        // 9. SYSTEM CSRRW (reg-source) : f3=001
        `uvm_do_with(item, {
            instr_out == {12'h001, 5'd2, 3'b001, 5'd1, `OPCODE_SYSTEM};
        })

        // 10. SYSTEM CSRRWI (imm-source) : f3=101
        `uvm_do_with(item, {
            instr_out == {12'h001, 5'd5, 3'b101, 5'd1, `OPCODE_SYSTEM};
        })

        // 11. SYSTEM CSRRCI : f3=111 (closes InstructionDecoder line-218 gap too)
        `uvm_do_with(item, {
            instr_out == {12'h001, 5'd3, 3'b111, 5'd1, `OPCODE_SYSTEM};
        })

        // 12. SYSTEM reserved f3=100, non-special imm (closes line-203 MISSING_ELSE)
        `uvm_do_with(item, {
            instr_out == {12'h123, 5'd2, 3'b100, 5'd1, `OPCODE_SYSTEM};
    })

    	// 13. SYSTEM f3=000, imm not matching ECALL/EBREAK/MRET —
//     closes InstructionDecoder.v line 202/203 MISSING_ELSE.
//     (Note: does NOT reach ControlUnit's SYSTEM branch — op_code
//     is never propagated for SYSTEM instructions by design, so
//     this only exercises InstructionDecoder's internal ecall/
//     ebreak/mret decode logic, which is the actual gap here.)
`uvm_do_with(item, {
    instr_out == {12'h123, 5'd0, 3'b000, 5'd0, `OPCODE_SYSTEM};
        })

	`uvm_do_with(item, {
    instr_out == {12'h123, 5'd0, 3'b000, 5'd0, `OPCODE_SYSTEM};
})
`uvm_info("SEQ", $sformatf("item13 instr_out=%0h imm_field=%0h fn3=%0h opcode=%0h",
    item.instr_out, item.instr_out[31:20], item.instr_out[14:12], item.instr_out[6:0]), UVM_LOW)

    endtask
endclass : decode_stage_coverage_closure_seq
