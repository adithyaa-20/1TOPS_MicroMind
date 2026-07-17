#!/bin/bash
#==========================================================================
# run.sh
# Compile + simulate decode_stage-level UVM testbench (VCS).
# Usage:
#   ./run.sh <test_name> [seed]
# Example:
#   ./run.sh decode_stage_directed_test
#   ./run.sh decode_stage_random_test 12345
#==========================================================================

set -e

TEST=${1:-decode_stage_base_test}
SEED=${2:-1}
SIMV=simv_decode_stage
COV_DIR=coverage_report

echo "=== Compiling decode_stage testbench (UVM) ==="
vcs -full64 -sverilog -ntb_opts uvm-1.2 \
    -timescale=1ns/1ps \
    -debug_access+all \
    -kdb \
    -cm line+cond+fsm+branch+tgl \
    -cm_dir ${COV_DIR} \
    -cm_hier ./cov.cfg \
    -f Decode_stage_filelist.f \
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
echo "  waveform    : decode_stage_tb_top.vcd"
echo "  coverage db : ${COV_DIR}"
echo ""
echo "To view coverage summary:"
echo "  urg -dir ${COV_DIR}.vdb -report urgReport"
