#!/bin/bash
# ============================================================
# PC (program_counter) UVM regression - matches alu_unit run.sh style
# ============================================================

TESTS=(
    Pc_all_src_test
    Pc_freeze_test
    Pc_buffer_full_test
    Pc_illegal_src_test
    Pc_random_test
    Pc_freeze_all_src_test
    Pc_buffer_full_all_src_test
    Pc_freeze_and_full_test
    Pc_src_pair_test
    Pc_reset_priority_test
    Pc_wrap_test
    Pc_target_pattern_test
    Pc_freeze_release_test
    Pc_sequential_run_test
    Pc_illegal_src_freeze_test
    Pc_stress_test
    Pc_extended_test
)

printf '+tree Pc_tb_top.dut_inst\n' > coverage_exclude.cfg
rm -rf simv_pc.vdb simv_pc coverage_report urgReport *.log

vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+.. +incdir+. +incdir+../header_files \
    ../header_files/header.vh \
    Pc_tb_top.sv Pc.v \
    +define+UVM_NO_DPI \
    -timescale=1ns/1ps -debug_access+all \
    -cm line+cond+tgl+branch+assert \
    -cm_dir simv_pc.vdb -cm_hier coverage_exclude.cfg \
    -o simv_pc -l compile.log 2>&1

if [ $? -ne 0 ]; then
    echo "Compilation FAILED"
    grep "^Error" compile.log
    exit 1
fi
echo "=== Compile OK ==="

for TEST in "${TESTS[@]}"; do
    echo "--- Running $TEST ---"
    ./simv_pc \
        -cm line+cond+tgl+branch+assert -cm_dir simv_pc.vdb -cm_hier coverage_exclude.cfg \
        -cm_name ${TEST} \
        +UVM_TESTNAME=${TEST} +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES \
        -l sim_${TEST}.log 2>&1

    if [ $? -ne 0 ]; then
        echo "Simulation FAILED for ${TEST}"
        exit 1
    fi

    if grep -q "UVM_ERROR :.*[1-9]" sim_${TEST}.log; then
        echo "!! ${TEST}: UVM_ERROR(s) found - check sim_${TEST}.log"
    else
        echo "-- ${TEST}: 0 UVM_ERROR"
    fi
done
echo "=== Simulation OK ==="

urg -dir simv_pc.vdb -report coverage_report -format both 2>&1

echo "============================================"
echo "Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
