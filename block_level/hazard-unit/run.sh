#!/bin/bash
# ============================================================
# compile.sh — compile the HazardUnit UVM testbench once.
#              Produces ./simv_hazard and the coverage DB dir.
#              Same settings as the compile step in run.sh.
#
# Usage:
#   ./compile.sh                          # default compile
#   CLK_PERIOD=20 ./compile.sh            # change clock period (default 10)
#   MAX_SIM_CYCLES=200000000 ./compile.sh # change watchdog limit
# ============================================================

CLK_PERIOD=${CLK_PERIOD:-10}
MAX_SIM_CYCLES=${MAX_SIM_CYCLES:-100000000}
VDB=simv_hazard.vdb
SIMV=simv_hazard
CM_FLAGS="line+cond+tgl+branch+assert"   # compile/simulation coverage metrics

# HazardUnit_tb_top.sv `includes the DUT (HazardUnit.v), interface, UVM
# components and assertions, so it is the ONLY file given to VCS.
# Listing the others here causes "Module previously declared".
SRC_FILES="HazardUnit_tb_top.sv"

# ------------------------------------------------------------
# 0. Check that every source file exists
# ------------------------------------------------------------
MISSING=0
for f in $SRC_FILES; do
    if [ ! -f "$f" ]; then echo "ERROR: source file not found: $f"; MISSING=1; fi
done
if [ $MISSING -ne 0 ]; then
    echo "Fix SRC_FILES at the top of compile.sh (run from: $(pwd))"
    exit 1
fi

# ------------------------------------------------------------
# 1. Clean previous build
# ------------------------------------------------------------
# NOTE: the top-level module is hazard_tb_top
printf '+tree hazard_tb_top.dut\nassert -module uvm_pkg\n' > coverage_exclude.cfg
rm -rf $VDB $SIMV $SIMV.daidir csrc compile.log

# ------------------------------------------------------------
# 2. Compile
# ------------------------------------------------------------
vcs -sverilog -full64 -ntb_opts uvm-1.2 +incdir+. -timescale=1ns/1ps \
    -debug_access+all \
    -cm $CM_FLAGS \
    -cm_dir $VDB -cm_hier coverage_exclude.cfg \
    -o $SIMV \
    $SRC_FILES \
    +define+UVM_NO_DPI \
    +define+CLK_PERIOD=$CLK_PERIOD \
    +define+MAX_SIM_CYCLES=$MAX_SIM_CYCLES \
    -l compile.log 2>&1

VCS_RC=$?
# VCS can return 0 even when it reports errors and builds no simv, so check
# the exit code, the log, AND that the executable exists.
if [ $VCS_RC -ne 0 ] || [ ! -x ./$SIMV ] || grep -qE "^Error-" compile.log; then
    echo ""
    echo "=== Compilation FAILED ==="
    grep -E -A4 "^Error-" compile.log
    echo "Full log: compile.log"
    exit 1
fi

echo ""
echo "=== Compile OK ==="
echo "Executable : ./$SIMV"
echo "Coverage DB: $VDB"
echo "Log        : compile.log"
exit 0
