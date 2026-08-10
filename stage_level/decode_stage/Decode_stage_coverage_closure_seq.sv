//==========================================================================
// decode_stage_coverage_closure_seq.sv
// Directed sequence closing ControlUnit COND/BRANCH gaps confirmed via
// Verdi CovSrc:
//   1. R-type SUB    (fn3=000, fn7=ALT)      line 239-241
//   2. R-type illegal fn7 (fn3=000, reserved) line 243-245
//   3. R-type SLL    (fn3=001, fn7=NORMAL)    line 251-252
//   4. I-type SRLI   (fn3=101, fn7=NORMAL)    line 382-383
//   5. I-type SRAI   (fn3=101, fn7=ALT)       line 385
//   6. Load LB       (fn3=000)                line 407
//   7. SYSTEM ECALL/EBREAK/MRET (fn3=000)     line 499-502
//   8. SYSTEM CSR reg-source group (fn3=001)  line 504-510
//   9. SYSTEM CSR imm-source group (fn3=101)  line 512-517
//  10. SYSTEM reserved fn3=100                line 519
//==========================================================================
class decode_stage_coverage_closure_seq extends uvm_sequence #(decode_stage_seq_item);
    `uvm_object_utils(decode_stage_coverage_closure_seq)

    function new(string name = "decode_stage_coverage_closure_seq");
        super.new(name);
    endfunction

    task body();
        decode_stage_seq_item item;

        // 1. R-type SUB : fn7=ALT(0x20), fn3=000
        `uvm_do_with(item, {
            instr_out == {7'b0100000, 5'd3, 5'd2, 3'b000, 5'd1, `OPCODE_RTYPE};
        })

        // 2. R-type illegal fn7 : fn3=000, fn7=reserved (not NORMAL/ALT/MEXT)
        `uvm_do_with(item, {
            instr_out == {7'b1111111, 5'd3, 5'd2, 3'b000, 5'd1, `OPCODE_RTYPE};
        })

        // 3. R-type SLL : fn3=001, fn7=NORMAL(0x00)
        `uvm_do_with(item, {
            instr_out == {7'b0000000, 5'd3, 5'd2, 3'b001, 5'd1, `OPCODE_RTYPE};
        })

        // 4. I-type SRLI : fn3=101, fn7=NORMAL(0x00), shamt=5
        `uvm_do_with(item, {
            instr_out == {7'b0000000, 5'd5, 5'd2, 3'b101, 5'd1, `OPCODE_ITYPE};
        })

        // 5. I-type SRAI : fn3=101, fn7=ALT(0x20), shamt=5
        `uvm_do_with(item, {
            instr_out == {7'b0100000, 5'd5, 5'd2, 3'b101, 5'd1, `OPCODE_ITYPE};
        })

        // 6. Load LB : fn3=000
        `uvm_do_with(item, {
            instr_out == {12'h004, 5'd2, 3'b000, 5'd1, `OPCODE_LTYPE};
        })

        // 7. SYSTEM ECALL/EBREAK/MRET group : fn3=000
        `uvm_do_with(item, {
            instr_out == {12'h000, 5'd0, 3'b000, 5'd0, `OPCODE_SYSTEM};
        })

        // 8. SYSTEM CSR reg-source group (CSRRW/CSRRS/CSRRC) : fn3=001
        `uvm_do_with(item, {
            instr_out == {12'h001, 5'd2, 3'b001, 5'd1, `OPCODE_SYSTEM};
        })

        // 9. SYSTEM CSR imm-source group (CSRRWI/CSRRSI/CSRRCI) : fn3=101
        `uvm_do_with(item, {
            instr_out == {12'h001, 5'd5, 3'b101, 5'd1, `OPCODE_SYSTEM};
        })

        // 10. SYSTEM reserved fn3=100
        `uvm_do_with(item, {
            instr_out == {12'h123, 5'd2, 3'b100, 5'd1, `OPCODE_SYSTEM};
        })
	// 10. SYSTEM reserved fn3=100
        `uvm_do_with(item, {
            instr_out == {12'h123, 5'd2, 3'b100, 5'd1, `OPCODE_SYSTEM};
        })

        // 8b. SYSTEM CSR reg-source : hit FUNCT3_2 disjunct (CSRRS)
        `uvm_do_with(item, {
            instr_out == {12'h001, 5'd2, 3'b010, 5'd1, `OPCODE_SYSTEM};
        })

        // 8c. SYSTEM CSR reg-source : hit FUNCT3_3 disjunct (CSRRC)
        `uvm_do_with(item, {
            instr_out == {12'h001, 5'd2, 3'b011, 5'd1, `OPCODE_SYSTEM};
        })

        // 9b. SYSTEM CSR imm-source : hit FUNCT3_6 disjunct (CSRRSI)
        `uvm_do_with(item, {
            instr_out == {12'h001, 5'd5, 3'b110, 5'd1, `OPCODE_SYSTEM};
        })

        // 9c. SYSTEM CSR imm-source : hit FUNCT3_7 disjunct (CSRRCI)
        `uvm_do_with(item, {
            instr_out == {12'h001, 5'd5, 3'b111, 5'd1, `OPCODE_SYSTEM};
        })

        // 7b. SYSTEM fn3=000, different imm : hit EBREAK/MRET imm variants
        `uvm_do_with(item, {
            instr_out == {12'h001, 5'd0, 3'b000, 5'd0, `OPCODE_SYSTEM};
        })
        `uvm_do_with(item, {
            instr_out == {12'h302, 5'd0, 3'b000, 5'd0, `OPCODE_SYSTEM};
        })
// 11. JALR illegal fn_3 = 3'b010 (closes branch line 88)
        `uvm_do_with(item, {
            instr_out == {12'h000, 5'd2, 3'b010, 5'd1, `OPCODE_JALR};
        })
	// 12. R-type FUNCT3_7 illegal fn_7 (closes branch+default line 175-178)
        `uvm_do_with(item, {
            instr_out == {7'b1111111, 5'd3, 5'd2, 3'b111, 5'd1, `OPCODE_RTYPE};
        })

	// 11. JALR illegal fn_3 = 3'b010 (closes branch line ~88/315-316)
        `uvm_do_with(item, {
            instr_out == {12'h000, 5'd2, 3'b010, 5'd1, `OPCODE_JALR};
        })
	// 12. R-type SLT : fn3=010, fn7=NORMAL(0x00) — instruction never issued
        `uvm_do_with(item, {
            instr_out == {7'b0000000, 5'd3, 5'd2, 3'b010, 5'd1, `OPCODE_RTYPE};
        })

        // 13. R-type FUNCT3_2 illegal fn7
        `uvm_do_with(item, {
            instr_out == {7'b1111111, 5'd3, 5'd2, 3'b010, 5'd1, `OPCODE_RTYPE};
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

    endtask
endclass : decode_stage_coverage_closure_seq

class close_slt_xor_mext_seq extends uvm_sequence #(decode_stage_seq_item);
  `uvm_object_utils(close_slt_xor_mext_seq)

  function new(string name = "close_slt_xor_mext_seq");
    super.new(name);
  endfunction

  task body();
    decode_stage_seq_item req;

    // R-type SLT: fn_3=010, fn_7=NORMAL (base ISA path)
    req = decode_stage_seq_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      req.c_opcode == 7'b0110011;
      req.c_fn3    == 3'b010;
      req.c_fn7    == 7'b0000000;
    });
    finish_item(req);

    // R-type MULSU: fn_3=010, fn_7=MEXT (M-extension path)
    req = decode_stage_seq_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      req.c_opcode == 7'b0110011;
      req.c_fn3    == 3'b010;
      req.c_fn7    == 7'b0000001;
    });
    finish_item(req);

    // R-type XOR: fn_3=100, fn_7=NORMAL (base ISA path)
    req = decode_stage_seq_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      req.c_opcode == 7'b0110011;
      req.c_fn3    == 3'b100;
      req.c_fn7    == 7'b0000000;
    });
    finish_item(req);

    // R-type DIV: fn_3=100, fn_7=MEXT (M-extension path)
    req = decode_stage_seq_item::type_id::create("req");
    start_item(req);
    assert(req.randomize() with {
      req.c_opcode == 7'b0110011;
      req.c_fn3    == 3'b100;
      req.c_fn7    == 7'b0000001;
    });
    finish_item(req);

  endtask
endclass
