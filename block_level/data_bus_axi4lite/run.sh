#!/bin/bash
# ── Step 1: Compile ──────────────────────────────────────────
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv \
    +incdir+../header_files \
    +incdir+. \
    ../common_riscv.sv/riscv_pkg.sv \
    DataBus_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_hier ./cov.cfg \
    -o simv_databus \
    -l compile.log
if [ $? -ne 0 ]; then
    echo "ERROR: Compilation failed — check compile.log"
    exit 1
fi
# ── Step 2: Simulate ─────────────────────────────────────────
./simv_databus \
    -no_save \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_hier ./cov.cfg \
    -cm_name databus_regression_v1 \
    +UVM_TESTNAME=DataBus_regression_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=500000000,YES \
    -l sim.log
# ── Step 3: Coverage Report ──────────────────────────────────
urg -dir simv_databus.vdb \
    -report coverage_report \
    -format text \
    -elfile ./excl.el
echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
