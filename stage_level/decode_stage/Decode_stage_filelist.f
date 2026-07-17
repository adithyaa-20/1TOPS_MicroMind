// decode_stage.f
// Compile filelist for decode-stage-level UVM verification.
// Adjust relative paths to match your actual directory layout.
+incdir+../../block_level/common_riscv.sv
+incdir+../../block_level/header_files
+incdir+../../block_level/inst_decoder
+incdir+../../block_level/control_unit
+incdir+../../block_level/reg_file
+incdir+../../block_level/extend_unit
+incdir+.

// -------------------------------------------------------------
// Master common package - MUST compile first. Every block file
// (`import riscv_pkg::*;`) and every block assertion depends on
// this for shared defines/macros (e.g. `I_TYPE, `I_JALR) and any
// shared base classes.
// -------------------------------------------------------------
../../block_level/common_riscv.sv/riscv_pkg.sv
// -------------------------------------------------------------
// DUT RTL (DecodeStage + its 4 sub-modules)
// -------------------------------------------------------------
../../block_level/inst_decoder/InstructionDecoder.v
../../block_level/control_unit/ControlUnit.v
../../block_level/reg_file/RegisterFile.v
../../block_level/extend_unit/extend_unit.v
DecodeStage.sv

// -------------------------------------------------------------
// Reused block-level interfaces (compiled standalone, outside
// their packages)
// -------------------------------------------------------------
../../block_level/inst_decoder/InstructionDecoder_if.sv
../../block_level/control_unit/ControlUnit_if.sv
../../block_level/reg_file/RegisterFile_if.sv
../../block_level/extend_unit/extend_unit_if.sv

// reused block-level assertions (bind-based, apply to DUT automatically)
../../block_level/inst_decoder/InstructionDecoder_assertion.sv
../../block_level/control_unit/ControlUnit_assertion.sv
../../block_level/reg_file/RegisterFile_assertion.sv
../../block_level/extend_unit/extend_unit_assertions.sv

// NEW - binds InstructionDecoder_assertion/cu_assertions/extend_unit_assertions
// at the DecodeStage level, since those 3 blocks are combinational and have
// no clk port of their own to bind against directly (RegisterFile_assertion
// already binds correctly on its own, no fix needed there).
Decode_stage_assertion_binds.sv

// -------------------------------------------------------------
// Reused block-level packages (must compile before decode_stage_pkg)
// -------------------------------------------------------------
../../block_level/inst_decoder/InstructionDecoder_pkg.sv
../../block_level/control_unit/control_unit_pkg.sv
../../block_level/reg_file/RegisterFile_pkg.sv
../../block_level/extend_unit/extend_unit_pkg.sv

// -------------------------------------------------------------
// New stage-level files
// -------------------------------------------------------------
Decode_stage_if.sv
Decode_stage_pkg.sv
Tb_top.sv
