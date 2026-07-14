#!/bin/bash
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
if [ ! -x ./simv_ifu ]; then
    echo "ERROR: simv_ifu was not produced despite a zero exit code — check compile.log"
    exit 1
fi

# ── Step 2: Simulate ─────────────────────────────────────────
./simv_ifu \
    -no_save \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_name ifu_regression_v1 \
    +UVM_TESTNAME=${1:-InstructionFetchUnit_sanity_test} \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=500000000,YES \
    -l sim.log
SIM_EXIT=$?

if [ ! -f sim.log ]; then
    echo "ERROR: simv_ifu did not produce sim.log — sim exit code ${SIM_EXIT}"
    exit 1
elif [ "${SIM_EXIT}" -ne 0 ]; then
    echo "WARNING: simv_ifu exited ${SIM_EXIT} — check sim.log"
elif grep -qE "UVM_FATAL *:.*[1-9]|UVM_ERROR *:.*[1-9]" sim.log; then
    echo "*** InstructionFetchUnit_sanity_test: FAIL (see sim.log) ***"
else
    echo "*** InstructionFetchUnit_sanity_test: PASS ***"
fi

# ── Step 3: Coverage Report ──────────────────────────────────
urg -dir simv_ifu.vdb \
    -report coverage_report \
    -format text

echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
if [ -f coverage_report/dashboard.txt ]; then
    cat coverage_report/dashboard.txt
else
    echo "WARNING: coverage_report/dashboard.txt not found — check urg exit status above."
fi
