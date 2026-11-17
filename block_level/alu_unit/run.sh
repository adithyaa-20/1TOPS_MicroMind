#!/bin/bash
printf '+tree AluUnit_tb_top.dut\n' > coverage_exclude.cfg
rm -rf simv_alu.vdb simv_alu coverage_report urgReport

vcs -sverilog -full64 -ntb_opts uvm-1.2 +incdir+.. +incdir+. +incdir+../common_riscv.sv ../common_riscv.sv/riscv_pkg.sv AluUnit_tb_top.sv AluUnit.v +define+UVM_NO_DPI -timescale=1ns/1ps -debug_access+all -cm line+cond+tgl+branch+assert -cm_dir simv_alu.vdb -cm_hier coverage_exclude.cfg -o simv_alu -l compile.log 2>&1
if [ $? -ne 0 ]; then
    echo "Compilation FAILED"
    grep "^Error" compile.log
    exit 1
fi
echo "=== Compile OK ==="

./simv_alu -cm line+cond+tgl+branch+assert -cm_dir simv_alu.vdb -cm_hier coverage_exclude.cfg -cm_name alu_regression_v1 +UVM_TESTNAME=AluUnit_full_test +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim.log 2>&1
if [ $? -ne 0 ]; then
    echo "Simulation FAILED"
    exit 1
fi
echo "=== Simulation OK ==="

urg -dir simv_alu.vdb -report coverage_report -format both 2>&1

# Pull functional coverage score from grpinfo.txt
FUNC=$(awk '/^SCORE/{getline; print $1; exit}' coverage_report/grpinfo.txt)

# Add a FUNC column to the hierarchy table
awk -v f="$FUNC" '
/^SCORE.*NAME$/ { sub(/ NAME$/, " FUNC   NAME"); print; hier=1; next }
hier && NF>=7 && $1 ~ /^[0-9.]+$/ { n=$NF; sub(/[^ ]+$/, ""); printf "%s%-6s %s\n", $0, f, n; hier=0; next }
{ print }' coverage_report/dashboard.txt > coverage_report/dashboard_func.txt

echo "============================================"
echo "Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard_func.txt
