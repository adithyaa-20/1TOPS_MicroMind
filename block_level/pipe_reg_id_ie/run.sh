#!/bin/bash

# ============================================================
# FILE    : run.sh
# DUT     : IdIeRegister
# PURPOSE : Compile, simulate and generate coverage report
# ============================================================

# ── Clean previous build artifacts ───────────────────────────
rm -rf simv_IdIe simv_IdIe.daidir simv_IdIe.vdb
rm -rf csrc *.log *.vcd *.vpd urgReport
rm -rf DVEfiles inter.vpd vc_hdrs.h ucli.key

# ── Compile ───────────────────────────────────────────────────
vcs -sverilog -full64                   \
    -debug_all                          \
    +incdir+.                           \
    +define+UVM_NO_DEPRECATED           \
    -ntb_opts uvm                       \
    -cm line+cond+fsm+tgl+branch        \
    -cm_dir simv_IdIe.vdb               \
    IdIeRegister.v                     \
    IdIeRegister_tb_top.sv              \
    -o simv_IdIe                        \
    -l compile.log

# ── Check compile status ──────────────────────────────────────
if [ $? -ne 0 ]; then
    echo "============================================"
    echo " COMPILATION FAILED — check compile.log"
    echo "============================================"
    exit 1
fi

echo "============================================"
echo " COMPILATION SUCCESSFUL"
echo "============================================"

# ── Simulate ──────────────────────────────────────────────────
# Default test : IdIeRegister_sanity_test
# Override via : ./run.sh IdIeRegister_regression_test
TESTNAME=${1:-IdIeRegister_sanity_test}

./simv_IdIe                             \
    -l sim.log                          \
    +UVM_TESTNAME=$TESTNAME             \
    +UVM_VERBOSITY=UVM_MEDIUM           \
    -cm line+cond+fsm+tgl+branch        \
    -cm_dir simv_IdIe.vdb               \
    +ntb_random_seed_automatic

# ── Check simulation status ───────────────────────────────────
if [ $? -ne 0 ]; then
    echo "============================================"
    echo " SIMULATION FAILED — check sim.log"
    echo "============================================"
    exit 1
fi

echo "============================================"
echo " SIMULATION SUCCESSFUL : $TESTNAME"
echo "============================================"

# ── Coverage report ───────────────────────────────────────────
urg -dir simv_IdIe.vdb                  \
    -format both                        \
    -report urgReport                   \
    -log urg.log

echo "============================================"
echo " COVERAGE REPORT : ./urgReport/dashboard.html"
echo "============================================"
