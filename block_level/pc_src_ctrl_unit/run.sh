#!/bin/bash

# ── Clean slate ──────────────────────────────────────────────
TEST=${1:-PcSrcCtrlUnit_regression_test}
rm -rf simv_coverage.vdb simv simv.daidir coverage_report urgReport csrc

# ── Compile ──────────────────────────────────────────────────
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+. \
    PcSrcCtrlUnit.v \
    PcSrcCtrlUnit_assertion.sv \
    PcSrcCtrlUnit_tb_top.sv \
    +define+UVM_NO_DEPRECATED \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_dir simv_coverage.vdb \
    -o simv \
    2>&1 | tee compile.log

if [ ${PIPESTATUS[0]} -ne 0 ]; then
    echo "Compilation FAILED. Check compile.log"
    grep "^Error" compile.log
    exit 1
fi

if [ ! -f ./simv ]; then
    echo "Compilation FAILED: simv not created. Check compile.log"
    exit 1
fi
echo "=== Compile OK ==="

# ── Simulate ─────────────────────────────────────────────────
./simv \
    +UVM_TESTNAME=$TEST \
    +UVM_VERBOSITY=UVM_MEDIUM \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_dir simv_coverage.vdb \
    2>&1 | tee sim.log

if [ ${PIPESTATUS[0]} -ne 0 ]; then
    echo "Simulation FAILED. Check sim.log"
    exit 1
fi
echo "=== Simulation OK ==="

# ── Coverage Report ──────────────────────────────────────────
urg -dir simv_coverage.vdb -report coverage_report -format both 2>&1

echo "============================================"
echo "Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
