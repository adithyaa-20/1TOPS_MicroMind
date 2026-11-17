#!/usr/bin/env bash
# Stop script on any error
set -e
# ── Step 1: Compile ──────────────────────────────────────────
# We list the interface first, then the RTL, then the TB files.
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv \
    +incdir+. \
    IfIdRegister_if.sv \
    IfIdRegister.v \
    ../common_riscv.sv/riscv_pkg.sv \
    IfIdRegister_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_hier coverage_filter.cfg \
    +define+UVM_NO_DPI \
     \
    -f excl_files.f \
    -o simv_IfId \
    -l compile.log
# ── Step 2: Simulate ─────────────────────────────────────────
./simv_IfId \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_hier coverage_filter.cfg \
    -cm_dir simv_IfId.vdb \
    -cm_name IfId_regression_v1 \
    +UVM_TESTNAME=IfIdRegister_regression_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=500000000,YES \
    -l sim.log
# ── Step 3: Coverage Report ──────────────────────────────────
urg -dir simv_IfId.vdb \
    -elfile cover_exclude.tcl \
    -report coverage_report \
    -format both
echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
if [ -f coverage_report/dashboard.txt ]; then
    cat coverage_report/dashboard.txt
else
    echo "Coverage report not generated - check compile.log or sim.log"
fi
