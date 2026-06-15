#!/bin/bash
rm -rf simv simv.daidir csrc DVEfiles vcdplus.vpd sim.log compile.log ucli.key *.vdb coverage_report

# ── Step 1: Compile ──────────────────────────────────────────
vcs -full64 \
    -sverilog \
    -ntb_opts uvm-1.2 \
    -top top \
    top.sv \
    pc.v \
    +incdir+. \
    -debug_access+all \
    -cm line+tgl+branch+assert \
    -cm_hier cov.cfg \
    +define+UVM_NO_DPI \
    -o simv \
    -l compile.log

if [ $? -ne 0 ]; then
    echo "Compilation FAILED — check compile.log"
    exit 1
fi
echo "Compilation PASSED"

# ── Step 2: Simulate ─────────────────────────────────────────
./simv \
    +UVM_TESTNAME=pc_all_tests_test \
    +UVM_VERBOSITY=UVM_MEDIUM \
    +UVM_TIMEOUT=500000000,YES \
    -cm line+tgl+branch+assert \
    -cm_dir simv.vdb \
    -l sim.log

if [ $? -ne 0 ]; then
    echo "Simulation FAILED — check sim.log"
    exit 1
fi
echo "Simulation PASSED"

# ── Step 3: Coverage Report ───────────────────────────────────
urg -dir simv.vdb \
    -format both \
    -report coverage_report

echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
