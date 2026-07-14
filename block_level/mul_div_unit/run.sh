#!/bin/bash
set -e

vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+. \
    +define+UVM_NO_DPI \
    -debug_access+all \
    -debug_region+cell+encrypt \
    -cm line+cond+fsm+tgl+branch+assert \
    MulDivUnit.v \
    MulDivUnit_tb_top.sv \
    -o simv_muldiv \
    -l compile.log

./simv_muldiv \
    -no_save \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_name muldiv_regression_v1 \
    +UVM_TESTNAME=MulDivUnit_final_fix_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=2000000000,YES \
    -l sim.log

urg -dir simv_muldiv.vdb -report coverage_report -format text

echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
