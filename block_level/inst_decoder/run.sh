#!/bin/bash
printf '+tree InstructionDecoder_tb_top.dut\n' > coverage_exclude.cfg
rm -rf simv_id.vdb simv_id coverage_report urgReport
vcs -sverilog -full64 -ntb_opts uvm-1.2 +incdir+.. +incdir+. InstructionDecoder_tb_top.sv InstructionDecoder.v +define+UVM_NO_DPI -timescale=1ns/1ps -debug_access+all -cm line+cond+tgl+branch+assert -cm_dir simv_id.vdb -cm_hier coverage_exclude.cfg -o simv_id -l compile.log 2>&1
if [ $? -ne 0 ]; then
    echo "Compilation FAILED"
    grep "^Error" compile.log
    exit 1
fi
echo "=== Compile OK ==="
./simv_id -cm line+cond+tgl+branch+assert -cm_dir simv_id.vdb -cm_hier coverage_exclude.cfg -cm_name id_regression_v1 +UVM_TESTNAME=InstructionDecoder_test +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim.log 2>&1
if [ $? -ne 0 ]; then
    echo "Simulation FAILED"
    exit 1
fi
echo "=== Simulation OK ==="
urg -dir simv_id.vdb -report coverage_report -format both 2>&1
echo "============================================"
echo "Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
