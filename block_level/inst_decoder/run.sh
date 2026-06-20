#!/bin/bash
# =============================================================================
# run.sh — VCS compile + simulate for InstructionDecoder UVM block-level TB
# Usage: ./run.sh [UVM_TESTNAME]   (default: InstructionDecoder_full_test)
# =============================================================================

TEST=${1:-InstructionDecoder_full_test}
TB_DIR=$(cd "$(dirname "$0")" && pwd)
COV_DIR="${TB_DIR}/coverage_report"
VDB_DIR="${TB_DIR}/simv_instructiondecoder.vdb"

printf '+tree InstructionDecoder_tb_top.dut\n' > coverage_exclude.cfg
printf 'toggle -module InstructionDecoder -signal zimm[31:5]\n' > toggle_exclude.cfg
rm -rf simv_instructiondecoder.vdb simv_instructiondecoder coverage_report urgReport

vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+"${TB_DIR}" \
    "${TB_DIR}/InstructionDecoder_if.sv" \
    "${TB_DIR}/InstructionDecoder.v" \
    "${TB_DIR}/InstructionDecoder_assertion.sv" \
    "${TB_DIR}/InstructionDecoder_tb_top.sv" \
    +define+UVM_NO_DPI \
    -timescale=1ns/1ps \
    -debug_access+all \
    -cm line+cond+tgl+branch+assert \
    -cm_dir "${VDB_DIR}" \
    -cm_hier coverage_exclude.cfg \
    -o simv_instructiondecoder \
    -l compile.log 2>&1

if [ $? -ne 0 ]; then
    echo "Compilation FAILED"
    grep "^Error" compile.log
    exit 1
fi
echo "=== Compile OK ==="

./simv_instructiondecoder \
    -cm line+cond+tgl+branch+assert \
    -cm_dir "${VDB_DIR}" \
    -cm_hier coverage_exclude.cfg \
    -cm_name instructiondecoder_regression_v1 \
    +UVM_TESTNAME=${TEST} \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=500000000,YES \
    -l sim.log 2>&1

if [ $? -ne 0 ]; then
    echo "Simulation FAILED"
    exit 1
fi
echo "=== Simulation OK ==="

urg -dir "${VDB_DIR}" -report coverage_report -format both 2>&1

echo "============================================"
echo "Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
