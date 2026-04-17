#!/usr/bin/env bash
# Stop script on any error
set -e

# ── Clean previous artifacts ─────────────────────────────────
rm -rf simv_IfId simv_IfId.vdb csrc coverage_report

# ── Step 1: Compile ──────────────────────────────────────────
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv \
    +incdir+. \
    IfIdRegister_if.sv \
    IfIdRegister.v \
    ../common_riscv.sv/riscv_pkg.sv \
    IfIdRegister_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_dir simv_IfId.vdb \
    +define+UVM_NO_DPI \
    -o simv_IfId \
    -l compile.log

# ── Check compile succeeded ───────────────────────────────────
if grep -i "^Error" compile.log; then
    echo "COMPILE FAILED — check compile.log"
    exit 1
fi

# ── Step 2: Simulate ─────────────────────────────────────────
./simv_IfId \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_dir simv_IfId.vdb \
    -cm_name IfId_regression_v1 \
    +UVM_TESTNAME=IfIdRegister_regression_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=500000000,YES \
    -l sim.log

# ── Check sim succeeded ───────────────────────────────────────
if grep -i "UVM_FATAL\|UVM_ERROR" sim.log; then
    echo "SIMULATION ERRORS FOUND — check sim.log"
    exit 1
fi

# ── Step 3: Coverage Report ──────────────────────────────────
urg -dir simv_IfId.vdb \
    -report coverage_report \
    -format text

echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
if [ -f coverage_report/dashboard.txt ]; then
    cat coverage_report/dashboard.txt
else
    echo "Coverage report not generated - check compile.log or sim.log"
fi
