#!/bin/bash
printf '+tree TrapHandler_tb_top.dut\nassert -module uvm_pkg\n' > coverage_exclude.cfg
rm -rf simv_trap.vdb simv_trap coverage_report urgReport
vcs -sverilog -full64 -ntb_opts uvm-1.2 +incdir+. -timescale=1ns/1ps -debug_access+all -cm line+cond+tgl+branch+assert -cm_dir simv_trap.vdb -cm_hier coverage_exclude.cfg -o simv_trap TrapHandler.v TrapHandler_assertion.sv TrapHandler_if.sv TrapHandler_tb_top.sv +define+UVM_NO_DPI -l compile.log 2>&1
if [ $? -ne 0 ]; then
    echo "Compilation FAILED"
    grep "^Error" compile.log
    exit 1
fi
echo "=== Compile OK ==="
./simv_trap -cm line+cond+tgl+branch+assert -cm_dir simv_trap.vdb -cm_hier coverage_exclude.cfg -cm_name trap_regression_v1 +UVM_TESTNAME=TrapHandler_full_test +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim.log 2>&1
if [ $? -ne 0 ]; then
    echo "Simulation FAILED"
    exit 1
fi
echo "=== Simulation OK ==="
urg -dir simv_trap.vdb -report coverage_report -format both 2>&1
echo "============================================"
echo "Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
