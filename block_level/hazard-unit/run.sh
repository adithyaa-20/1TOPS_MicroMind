#!/bin/bash
# ── Step 1: Compile ──────────────────────────────────────────
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv \
    +incdir+../header_files \
    +incdir+. \
    ../common_riscv.sv/riscv_pkg.sv \
    HazardUnit_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    +define+UVM_NO_DPI \
    -o simv_ext \
    -l compile.log

if [ $? -ne 0 ]; then
    echo "ERROR: Compilation failed — check compile.log"
    exit 1
fi

# ── Step 2: Simulate ─────────────────────────────────────────
./simv_ext \
    -no_save \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_name hazard_regression_v1 \
    +UVM_TESTNAME=hazard_regression_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=500000000,YES \
    -l sim.log

# ── Step 3: Coverage Report ──────────────────────────────────
urg -dir simv_ext.vdb \
    -report coverage_report \
    -format text

echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
