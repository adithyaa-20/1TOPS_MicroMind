// ---------------------------------------------------------
// Include directories (+incdir+)
// ---------------------------------------------------------
+incdir+header_files
+incdir+pipe_reg_if_id
+incdir+pipe_reg_id_ie
+incdir+csr_unit
+incdir+trap_handler
+incdir+inst_decoder
+incdir+control_unit
+incdir+reg_file
+incdir+extend_unit
+incdir+hazard-unit
+incdir+fetch_stage
+incdir+decode_stage
+incdir+execute_stage

// ---------------------------------------------------------
// Source files
// ---------------------------------------------------------
header.vh

// Package must come before anything that imports it
// (RiscvTop.sv and core_sanity_tb.sv both `import core_memory_pkg::*;`)
core_memory_pkg.sv

// Leaf modules used by FetchStage / ExecuteStage
Pc.v
InstructionFetchUnit.v
PrefetchBuffer.v
PcSrcCtrlUnit.v
AluUnit.v
LsbClear.v
DataBus_AXI4Lite.v
MulDivUnit.v
ResultMux.v

// Stage wrappers and pipeline registers
FetchStage.sv
IfIdRegister.v
DecodeStage.sv
IdIeRegister.v
ExecuteStage.sv

// Decode-stage support
CsrUnit.v
TrapHandler.v
InstructionDecoder.v
ControlUnit.v
RegisterFile.v
ExtendUnit.v
HazardUnit.v

// Top level
RiscvTop.sv

// Memory models
imem_model.sv
dmem_model.sv

// Testbench
core_sanity_tb.sv
