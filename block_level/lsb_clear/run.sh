#!/bin/bash
# ── Clean slate ──────────────────────────────────────────────
TEST=${1:-LsbClear_test}
rm -rf simv_lsbclear.vdb simv_lsbclear coverage_report urgReport

# ── Compile ──────────────────────────────────────────────────
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+. \
    +v2k \
    LsbClear.v \
    LsbClear_if.sv \
    LsbClear_assertion.sv \
    LsbClear_tb_top.sv \
    +define+UVM_NO_DEPRECATED \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_tgl portsonly \
    -cm_dir simv_lsbclear.vdb \
    -o $(pwd)/simv_lsbclear \
    2>&1 | tee compile.log

if [ ${PIPESTATUS[0]} -ne 0 ]; then
    echo "Compilation FAILED. Check compile.log"
    grep "^Error" compile.log
    exit 1
fi

if [ ! -f ./simv_lsbclear ]; then
    echo "Compilation FAILED: simv_lsbclear not created. Check compile.log"
    exit 1
fi
echo "=== Compile OK ==="

# ── Simulate ─────────────────────────────────────────────────
./simv_lsbclear \
    +UVM_TESTNAME=$TEST \
    +UVM_VERBOSITY=UVM_MEDIUM \
    +UVM_TIMEOUT=50000,NO \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_dir simv_lsbclear.vdb \
    2>&1 | tee sim.log

if [ ${PIPESTATUS[0]} -ne 0 ]; then
    echo "Simulation FAILED. Check sim.log"
    exit 1
fi
echo "=== Simulation OK ==="

# ── Coverage Report ──────────────────────────────────────────
urg -dir simv_lsbclear.vdb -report coverage_report -format both 2>&1
echo "============================================"
echo "Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
