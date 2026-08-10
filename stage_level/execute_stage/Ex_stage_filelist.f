// Ex_stage_filelist.f
+incdir+../../block_level/common_riscv.sv
+incdir+../../block_level/header_files
+incdir+.

// ---- shared / common ----
../../block_level/common_riscv.sv/riscv_pkg.sv
../../block_level/header_files/header.vh
+incdir+../../block_level/alu_unit
../../block_level/alu_unit/AluUnit_if.sv
../../block_level/alu_unit/alu_pkg.sv

+incdir+../../block_level/data_bus
../../block_level/data_bus/DataBus_AXI4Lite_if.sv    
../../block_level/data_bus/data_bus_pkg.sv

+incdir+../../block_level/lsb_clear
../../block_level/lsb_clear/LsbClear_if.sv 
../../block_level/lsb_clear/lsb_clear_pkg.sv

+incdir+../../block_level/mul_div_unit
../../block_level/mul_div_unit/MulDivUnit_if.sv
../../block_level/mul_div_unit/mul_div_pkg.sv

+incdir+../../block_level/pc_src_ctrl_unit
../../block_level/pc_src_ctrl_unit/PcSrcCtrlUnit_if.sv
../../block_level/pc_src_ctrl_unit/pc_src_ctrl_pkg.sv

+incdir+../../block_level/result_mux
../../block_level/result_mux/ResultMux_if.sv
../../block_level/result_mux/result_mux_pkg.sv
// ---- DUT + sub-modules (local copies) ----
PcSrcCtrlUnit.v
AluUnit.v
DataBus_AXI4Lite.v
LsbClear.v
ResultMux.v
MulDivUnit.v
ExecuteStage.sv

// ---- TB interface ----
ExecuteStage_if.sv

// ---- stage-level UVM package ----
Ex_stage_pkg.sv

ExecuteStage_tb_top.sv
