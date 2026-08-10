// ---------------------------------------------------------
// Include directories (+incdir+)
// ---------------------------------------------------------
+incdir+./block_level/header_files
+incdir+./block_level/pipe_reg_if_id
+incdir+./block_level/pipe_reg_id_ie
+incdir+./block_level/csr_unit
+incdir+./block_level/trap_handler
+incdir+./block_level/inst_decoder
+incdir+./block_level/control_unit
+incdir+./block_level/reg_file
+incdir+./block_level/extend_unit
+incdir+./block_level/hazard-unit
+incdir+./stage_level/fetch_stage
+incdir+./stage_level/decode_stage
+incdir+./stage_level/execute_stage

// ---------------------------------------------------------
// Source files
// ---------------------------------------------------------
./block_level/header_files/header.vh
./stage_level/fetch_stage/FetchStage.sv
./block_level/pipe_reg_if_id/IfIdRegister.v
./stage_level/decode_stage/DecodeStage.sv
./block_level/pipe_reg_id_ie/IdIeRegister.v
./stage_level/execute_stage/ExecuteStage.sv
./block_level/csr_unit/CsrUnit.v
./block_level/trap_handler/TrapHandler.v
./block_level/inst_decoder/InstructionDecoder.v
./block_level/control_unit/ControlUnit.v
./block_level/reg_file/RegisterFile.v
./block_level/extend_unit/ExtendUnit.v
./block_level/hazard-unit/HazardUnit.v
