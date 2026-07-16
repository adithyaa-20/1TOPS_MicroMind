#!/bin/bash
# ── Step 0: Clean slate ───────────────────────────────────────
rm -rf simv_ifu.vdb simv_ifu.daidir coverage_report csrc simv_ifu

# ── Step 1: Compile ──────────────────────────────────────────
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv \
    +incdir+../header_files \
    +incdir+. \
    ../common_riscv.sv/riscv_pkg.sv \
    InstructionFetchUnit.v \
    InstructionFetchUnit_assertion.sv \
    InstructionFetchUnit_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    +define+UVM_NO_DPI \
    -o simv_ifu \
    -l compile.log
if [ $? -ne 0 ]; then
    echo "ERROR: Compilation failed — check compile.log"
    exit 1
fi

# ── Step 2: Simulate ─────────────────────────────────────────
./simv_ifu \
    -no_save \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_name ifu_regression_v1 \
    +UVM_TESTNAME=InstructionFetchUnit_regression_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=500000000,YES \
    -l sim.log
if [ $? -ne 0 ]; then
    echo "ERROR: Simulation failed — check sim.log"
    exit 1
fi

# ── Step 3: Coverage Report ──────────────────────────────────
rm -rf coverage_report
urg -dir simv_ifu.vdb \
    -elfile final_exclusions.el \
    -elfile final_exclusions.el \
    -report coverage_report \
    -format text
echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
