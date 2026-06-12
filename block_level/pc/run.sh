#!/bin/bash

rm -rf simv simv.daidir csrc DVEfiles vcdplus.vpd sim.log compile.log ucli.key *.vdb

vcs -full64 \
    -sverilog \
    -ntb_opts uvm-1.2 \
    -top top \
    top.sv \
    pc.v \
    +incdir+. \
    -debug_access+all \
    -cm line+tgl+branch \
    -o simv \
    -l compile.log

if [ $? -ne 0 ]; then
    echo "Compilation FAILED — check compile.log"
    exit 1
fi

echo "Compilation PASSED"

./simv \
    +UVM_TESTNAME=pc_all_tests_test \
    +UVM_VERBOSITY=UVM_MEDIUM \
    -cm line+tgl+branch \
    -l sim.log

if [ $? -ne 0 ]; then
    echo "Simulation FAILED — check sim.log"
    exit 1
fi

echo "Simulation PASSED"

urg -dir simv.vdb \
    -format text \
    -report coverage_report

echo "Coverage report generated in coverage_report/"
