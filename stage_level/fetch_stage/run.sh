#!/bin/bash
#==========================================================================
# run.sh
# Compile + simulate if_stage (FetchStage)-level UVM testbench (VCS).
# Usage:
#   ./run.sh <test_name> [seed]
# Example:
#   ./run.sh FetchStage_base_test
#   ./run.sh FetchStage_flush_test 12345
#==========================================================================
set -e
TEST=${1:-FetchStage_base_test}
SEED=${2:-1}
SIMV=simv_if_stage
COV_DIR=coverage_report
URG_REPORT_DIR=urgReport
echo "=== Compiling if_stage testbench (UVM) ==="
vcs -full64 -sverilog -ntb_opts uvm-1.2 \
    -timescale=1ns/1ps \
    -debug_access+all \
    -kdb \
    -cm line+cond+fsm+branch+tgl \
    -cm_dir ${COV_DIR} \
    -cm_hier ./cov.cfg \
    -f If_stage_filelist.f \
    -l compile.log \
    -o ${SIMV}
echo "=== Running test: ${TEST}  (seed=${SEED}) ==="
./${SIMV} \
    +UVM_TESTNAME=${TEST} \
    +ntb_random_seed=${SEED} \
    -cm line+cond+fsm+branch+tgl \
    -cm_dir ${COV_DIR} \
    -cm_name ${TEST}_seed${SEED} \
    -cm_hier ./cov.cfg \
    -l sim.log
echo "=== Done ==="
echo "  compile log : compile.log"
echo "  sim log     : sim.log"
echo "  waveform    : fetch_stage_tb_top.vcd"
echo "  coverage db : ${COV_DIR}"
echo ""
# --- Locate the actual coverage database directory on disk ---
# VCS does NOT always append .vdb automatically to whatever is passed to
# -cm_dir; it depends on version/options. Check both possibilities so the
# urg step below doesn't silently point at a nonexistent path.
if [ -d "${COV_DIR}.vdb" ]; then
    CM_DB="${COV_DIR}.vdb"
elif [ -d "${COV_DIR}" ]; then
    CM_DB="${COV_DIR}"
else
    echo "ERROR: could not find coverage database (looked for ${COV_DIR}.vdb and ${COV_DIR})"
    exit 1
fi
echo "=== Generating coverage dashboard (urg) ==="
urg -dir ${CM_DB} -report ${URG_REPORT_DIR} -format both
echo ""
echo "=== Coverage Dashboard ==="
if [ -f "${URG_REPORT_DIR}/dashboard.txt" ]; then
    cat ${URG_REPORT_DIR}/dashboard.txt
else
    echo "WARNING: ${URG_REPORT_DIR}/dashboard.txt not found. Check urg output above for errors."
fi
echo ""
echo "To view the full HTML report:"
echo "  ${URG_REPORT_DIR}/dashboard.html"
