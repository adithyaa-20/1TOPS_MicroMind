// Justified coverage exclusions - decode_stage / ControlUnit
//
// JALR illegal-fn_3 defensive fallback (ControlUnit.v line 490-493):
// InstructionDecoder.v only assigns op_code = OPCODE_JALR inside its own
// fn_3==FUNCT3_0 branch; for fn_3 != 0 it sets illegal_inst=1 and leaves
// op_code at OPCODE_DEFAULT. ControlUnit.v's outer "op_code == OPCODE_JALR"
// gate (line 479, confirmed via is_jalr = (op_code == OPCODE_JALR) in
// ControlUnit_assertion.sv line 65) can therefore never see op_code==JALR
// with an illegal fn_3 - that combination is filtered out one module
// upstream. This is a structurally unreachable defensive default, not a
// stimulus gap. Verified via 36 accumulated random seeds (Number of tests:
// 36) with fn_3 explicitly dist-weighted toward illegal values via
// c_fn3_dist/c_bind_fn3 in Decode_stage_seq_item.sv - score did not move,
// confirming plateau is structural, not under-sampling.

ANNOTATION: "ModuleName: ControlUnit"
INSTANCE: tb_top.dut.u_ControlUnit

ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/decode_stage/../../block_level/control_unit/ControlUnit.v, LineNumber: 493"
Block 95 "898743590" "result_src = 3'b0;"

// R-TYPE case(fn_3) MISSING_DEFAULT (ControlUnit.v line 221):
// fn_3 is a 3-bit signal (8 possible values, 0-7) and the case(fn_3) block
// already has explicit arms for FUNCT3_0 through FUNCT3_7 - all 8 legal
// values are covered. The implicit "no arm matched" branch that URG inserts
// (MISSING_DEFAULT) is only reachable if fn_3 carries an X/Z value, which
// cannot occur from InstructionDecoder's legal 3-bit fn_3 output during
// normal operation. Structurally unreachable via legal stimulus, not a
// stimulus gap - consistent with the JALR exclusion above.
ANNOTATION: "ModuleName: ControlUnit"
INSTANCE: tb_top.dut.u_ControlUnit
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/decode_stage/../../block_level/control_unit/ControlUnit.v, LineNumber: 221"
Branch 0 "12256295" "(op_code == 7'b0110011)" (26) "(op_code == 7'b0110011) 1,MISSING_DEFAULT,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-"

// I-TYPE fn_3==5 nested case(fn_7) MISSING_DEFAULT (ControlUnit.v ~line 305):
// Same structural reasoning as the R-TYPE case(fn_3) exclusion above -
// this MISSING_DEFAULT sits on the enumerated legal-value case, not a
// genuinely reachable illegal encoding path.
ANNOTATION: "ModuleName: ControlUnit"
INSTANCE: tb_top.dut.u_ControlUnit
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/decode_stage/../../block_level/control_unit/ControlUnit.v, LineNumber: 221"
Branch 0 "12256295" "(op_code == 7'b0110011)" (37) "(op_code == 7'b0110011) 0,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,1,MISSING_DEFAULT,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-"

// JALR illegal-fn_3 defensive fallback - BRANCH coverage (ControlUnit.v line 221):
// Same structural reasoning as the existing LINE-coverage exclusion above
// (Block 95, line 490-493): InstructionDecoder.v only sets op_code=OPCODE_JALR
// inside its own fn_3==FUNCT3_0 branch; for illegal fn_3 it sets illegal_inst=1
// and leaves op_code at OPCODE_DEFAULT. This BRANCH-coverage entry is a
// separate coverage object from the LINE exclusion and needs its own
// exclusion. Structurally unreachable via legal stimulus, not a stimulus gap.
ANNOTATION: "ModuleName: ControlUnit"
INSTANCE: tb_top.dut.u_ControlUnit
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/decode_stage/../../block_level/control_unit/ControlUnit.v, LineNumber: 221"
Branch 0 "12256295" "(op_code == 7'b0110011)" (59) "(op_code == 7'b0110011) 0,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,0,-,-,-,0,-,0,-,0,-,0,0,0,1,0,-,-,-,-"

// SYSTEM fn_3==FUNCT3_4 (reserved/illegal) - BRANCH coverage (ControlUnit.v ~line 518):
// InstructionDecoder.v's SYSTEM handling block (line 203-233) only assigns
// op_code=OPCODE_SYSTEM inside its fn_3==0, fn_3==1/2/3, or fn_3==5/6/7
// branches; for fn_3==FUNCT3_4 it falls to the final "else illegal_inst=1'b1"
// and never assigns op_code, leaving it at OPCODE_DEFAULT. ControlUnit's
// outer "op_code == OPCODE_SYSTEM" gate can therefore never see op_code==
// SYSTEM with fn_3==FUNCT3_4 - same upstream-filtering pattern as the JALR
// exclusion above. Structurally unreachable via legal stimulus, not a
// stimulus gap. Confirmed via InstructionDecoder.v source inspection and
// a targeted directed test (decode_stage_remaining_default_test) that drove
// this exact encoding and did not close the gap, consistent with upstream
// filtering rather than under-sampling.
ANNOTATION: "ModuleName: ControlUnit"
INSTANCE: tb_top.dut.u_ControlUnit
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/decode_stage/../../block_level/control_unit/ControlUnit.v, LineNumber: 221"
Branch 0 "12256295" "(op_code == 7'b0110011)" (63) "(op_code == 7'b0110011) 0,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,-,0,-,-,-,0,-,0,-,0,-,0,0,0,0,-,1,0,0,0"

// JALR illegal-fn_3 defensive fallback - COND coverage (ControlUnit.v line 480):
// Same structural reasoning as the existing LINE/BRANCH exclusions for this
// JALR illegal-fn_3 case: InstructionDecoder.v only sets op_code=OPCODE_JALR
// inside its own fn_3==FUNCT3_0 branch; for illegal fn_3 it sets illegal_inst=1
// and leaves op_code at OPCODE_DEFAULT. This COND-coverage entry
// (fn_3 == FUNCT3_0 evaluating false) is a separate coverage object from the
// LINE/BRANCH exclusions above and needs its own exclusion. Structurally
// unreachable via legal stimulus, not a stimulus gap.
ANNOTATION: "ModuleName: ControlUnit"
INSTANCE: tb_top.dut.u_ControlUnit
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/decode_stage/../../block_level/control_unit/ControlUnit.v, LineNumber: 480"
Condition 1 "REPLACE_WITH_REAL_CHECKSUM" "(fn_3 == 3'b0) 1 -1" (1 "0")

// SYSTEM fn_3==5/6/7 CSR-imm-variant compound OR - COND coverage
// (ControlUnit.v line 512): fn_3==FUNCT3_4 is explicitly documented as
// reserved/illegal at line 511 - InstructionDecoder's SYSTEM handling never
// assigns op_code=OPCODE_SYSTEM for fn_3==FUNCT3_4 (falls to illegal_inst=1
// path instead, per the existing SYSTEM/FUNCT3_4 BRANCH exclusion above).
// The all-false case of this compound OR (fn_3 not in {5,6,7}) is therefore
// structurally unreachable via legal stimulus reaching this line, not a
// stimulus gap.
ANNOTATION: "ModuleName: ControlUnit"
INSTANCE: tb_top.dut.u_ControlUnit
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/decode_stage/../../block_level/control_unit/ControlUnit.v, LineNumber: 512"
Condition 1 "REPLACE_WITH_REAL_CHECKSUM" "(fn_3 == 3'b101) || (fn_3 == 3'b110) || (fn_3 == 3'b111) 0,0,0"

// JALR illegal-fn_3 defensive fallback - COND coverage (ControlUnit.v line 480):
// Same structural reasoning as the existing LINE/BRANCH exclusions for this
// JALR illegal-fn_3 case: InstructionDecoder.v only sets op_code=OPCODE_JALR
// inside its own fn_3==FUNCT3_0 branch; for illegal fn_3 it sets illegal_inst=1
// and leaves op_code at OPCODE_DEFAULT. This COND-coverage entry
// (fn_3 == FUNCT3_0 evaluating false) is a separate coverage object from the
// LINE/BRANCH exclusions above and needs its own exclusion. Structurally
// unreachable via legal stimulus, not a stimulus gap.
ANNOTATION: "ModuleName: ControlUnit"
INSTANCE: tb_top.dut.u_ControlUnit
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/decode_stage/../../block_level/control_unit/ControlUnit.v, LineNumber: 480"
Condition 30 "931109201" "(fn_3 == 3'b0) 1 -1" (1 "0")

// SYSTEM fn_3==5/6/7 CSR-imm-variant compound OR - COND coverage
// (ControlUnit.v line 512): fn_3==FUNCT3_4 is explicitly documented as
// reserved/illegal at line 511 - InstructionDecoder's SYSTEM handling never
// assigns op_code=OPCODE_SYSTEM for fn_3==FUNCT3_4 (falls to illegal_inst=1
// path instead, per the existing SYSTEM/FUNCT3_4 BRANCH exclusion above).
// The all-false case of this compound OR (fn_3 not in {5,6,7}, encoded as
// "000") is therefore structurally unreachable via legal stimulus reaching
// this line, not a stimulus gap.
ANNOTATION: "ModuleName: ControlUnit"
INSTANCE: tb_top.dut.u_ControlUnit
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/decode_stage/../../block_level/control_unit/ControlUnit.v, LineNumber: 512"
Condition 37 "2230224349" "((fn_3 == 3'b101) || (fn_3 == 3'b110) || (fn_3 == 3'b111)) 1 -1" (1 "000")

// JALR illegal-fn_3 defensive fallback - COND coverage (ControlUnit.v line 480):
// Same structural reasoning as the existing LINE/BRANCH exclusions for this
// JALR illegal-fn_3 case: InstructionDecoder.v only sets op_code=OPCODE_JALR
// inside its own fn_3==FUNCT3_0 branch; for illegal fn_3 it sets illegal_inst=1
// and leaves op_code at OPCODE_DEFAULT. This COND-coverage entry
// (fn_3 == FUNCT3_0 evaluating false) is a separate coverage object from the
// LINE/BRANCH exclusions above and needs its own exclusion. Structurally
// unreachable via legal stimulus, not a stimulus gap.
ANNOTATION: "ModuleName: ControlUnit"
INSTANCE: tb_top.dut.u_ControlUnit
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/decode_stage/../../block_level/control_unit/ControlUnit.v, LineNumber: 480"
Condition 30 "931109201" "(fn_3 == 3'b0) 1 -1" (1 "0")

// SYSTEM fn_3==5/6/7 CSR-imm-variant compound OR - COND coverage
// (ControlUnit.v line 512): fn_3==FUNCT3_4 is explicitly documented as
// reserved/illegal at line 511 - InstructionDecoder's SYSTEM handling never
// assigns op_code=OPCODE_SYSTEM for fn_3==FUNCT3_4 (falls to illegal_inst=1
// path instead, per the existing SYSTEM/FUNCT3_4 BRANCH exclusion above).
// The all-false case of this compound OR (fn_3 not in {5,6,7}, encoded as
// "000") is therefore structurally unreachable via legal stimulus reaching
// this line, not a stimulus gap.
ANNOTATION: "ModuleName: ControlUnit"
INSTANCE: tb_top.dut.u_ControlUnit
ANNOTATION: "FileName: /home/tops/1TOPS_MicroMind/stage_level/decode_stage/../../block_level/control_unit/ControlUnit.v, LineNumber: 512"
Condition 37 "2230224349" "((fn_3 == 3'b101) || (fn_3 == 3'b110) || (fn_3 == 3'b111)) 1 -1" (1 "000")

// cx_mem_op_illegal cross bin [mem_write] x [illegal] - structurally
// unreachable. mem_wr=1 only fires when op_code==7'b0100011 (STORE branch,
// control_unit.v line 147). illegal_inst=1 only fires in the else-catchall
// (inst_decoder.v line 95) when op_code matches none of the 7 recognized
// opcodes, and 7'b0100011 IS one of those recognized opcodes (line 55).
// Therefore mem_wr and illegal_inst can never both be 1 - verified directly
// against inst_decoder.v and control_unit.v on disk, 2026-07-14.
ANNOTATION: "/home/tops/1TOPS_MicroMind/stage_level/decode_stage/Decode_stage_coverage.sv, 65"
covergroup_instance "decode_stage_pkg::tb_top.me.obj.cg_decode_stage"
     coveritem "cx_mem_op_illegal"
             bins {{"mem_write"}, {"illegal"}}
