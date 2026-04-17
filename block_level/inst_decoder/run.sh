#!/usr/bin/bash

# ============================================================
#  run.sh — RISC-V SoC Unit Testbench (inst_decoder)
# ============================================================

# 1. DIRECTORY CONFIGURATION (Full Absolute Paths)
PROJ_ROOT="/home/tops"
VERIF_BASE="$PROJ_ROOT/verification/pipeline_if_id"
COMMON_DIR="$VERIF_BASE/common_riscv.sv"
# Pointing to the specific location you provided:
RTL_DIR="$VERIF_BASE/inst_decoder" 
UNIT_DIR="$VERIF_BASE/inst_decoder"

# 2. TEST SELECTION
TEST=${TEST:-inst_decoder_directed_test}

echo "--------------------------------------------------------"
echo "Compiling RISC-V Unit: inst_decoder"
echo "RTL Location: $RTL_DIR/inst_decoder.v"
echo "--------------------------------------------------------"

# 3. COMPILATION (VCS)
# -cm enables Code Coverage (Line, Cond, FSM, Tgl, Branch, Assert)
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+$COMMON_DIR \
    +incdir+$UNIT_DIR \
    +define+UVM_NO_DPI \
    $COMMON_DIR/riscv_pkg.sv \
    $RTL_DIR/inst_decoder.v \
    $UNIT_DIR/inst_decoder_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    -l $UNIT_DIR/compile.log \
    -o $UNIT_DIR/simv_dec

# Exit if compilation fails
if [ $? -ne 0 ]; then
    echo "ERROR: Compilation Failed! Check $UNIT_DIR/compile.log"
    exit 1
fi

# 4. SIMULATION
# The -cm flag here ensures Functional Coverage data is saved to the .vdb
echo "Running Simulation: $TEST"
$UNIT_DIR/simv_dec \
    +UVM_TESTNAME=${TEST} \
    +UVM_VERBOSITY=UVM_MEDIUM \
    -cm line+cond+fsm+tgl+branch+assert \
    -l $UNIT_DIR/sim.log

echo "--------------------------------------------------------"
echo "Simulation Finished. Check $UNIT_DIR/sim.log"
echo "To view Functional & Code Coverage, run: dve -cov -covdir simv_dec.vdb &"
echo "--------------------------------------------------------"
