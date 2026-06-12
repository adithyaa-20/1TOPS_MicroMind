#!/bin/bash
# ── Clean slate ──────────────────────────────────────────────
TEST=${1:-ResultMux_test}
rm -rf simv_resultmux.vdb simv_resultmux coverage_report urgReport

# ── Compile ──────────────────────────────────────────────────
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+. \
    ResultMux.v \
    ResultMux_if.sv \
    ResultMux_assertion.sv \
    ResultMux_tb_top.sv \
    +define+UVM_NO_DEPRECATED \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_tgl portsonly \
    -cm_dir simv_resultmux.vdb \
    -o simv_resultmux \
    2>&1 | tee compile.log

if [ ${PIPESTATUS[0]} -ne 0 ]; then
    echo "Compilation FAILED. Check compile.log"
    grep "^Error" compile.log
    exit 1
fi

if [ ! -f ./simv_resultmux ]; then
    echo "Compilation FAILED: simv_resultmux not created. Check compile.log"
    exit 1
fi
echo "=== Compile OK ==="

# ── Simulate ─────────────────────────────────────────────────
./simv_resultmux \
    +UVM_TESTNAME=$TEST \
    +UVM_VERBOSITY=UVM_MEDIUM \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_dir simv_resultmux.vdb \
    2>&1 | tee sim.log

if [ ${PIPESTATUS[0]} -ne 0 ]; then
    echo "Simulation FAILED. Check sim.log"
    exit 1
fi
echo "=== Simulation OK ==="

# ── Coverage Report ──────────────────────────────────────────
urg -dir simv_resultmux.vdb -report coverage_report -format both 2>&1
echo "============================================"
echo "Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
