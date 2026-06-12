#!/usr/bin/env bash
set -e
# ── Step 1: Compile ──────────────────────────────────────────
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv \
    +incdir+. \
    IdIeRegister_if.sv \
    IdIeRegister.v \
    ../common_riscv.sv/riscv_pkg.sv \
    IdIeRegister_assertions.sv \
    IdIeRegister_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_hier coverage_filter.cfg \
    +define+UVM_NO_DPI \
    -o simv_IdIe \
    -l compile.log
# ── Step 2: Simulate ─────────────────────────────────────────
./simv_IdIe \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_hier coverage_filter.cfg \
    -cm_dir simv_IdIe.vdb \
    -cm_name IdIe_regression_v1 \
    +UVM_TESTNAME=IdIeRegister_regression_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=5000000000,YES \
    -l sim.log
# ── Step 3: Coverage Report ──────────────────────────────────
urg -dir simv_IdIe.vdb \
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
