#!/bin/bash

# ── Step 1: Compile ──────────────────────────────────────────
# Removed -cm_hier "cu_tb_top.dut" because it requires an external text file.
# Using -cm line+cond+fsm+tgl+branch+assert to enable all coverage types.
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv \
    +incdir+. \
    ../common_riscv.sv/riscv_pkg.sv \
    ControlUnit_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    +define+UVM_NO_DPI \
    -o simv_ext \
    -l compile.log

# ── Step 2: Simulate ─────────────────────────────────────────
# Added -no_save to avoid the ASLR warning in your logs.
./simv_ext \
    -no_save \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_name cu_regression_v1 \
    +UVM_TESTNAME=cu_regression_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=500000000,YES \
    -l sim.log

# ── Step 3: Coverage Report ──────────────────────────────────
# Removed the -hier flag which was failing and causing the 26% branch score.
# This will now generate a report for the complete hierarchy.
urg -dir simv_ext.vdb \
    -report coverage_report \
    -format text

echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
