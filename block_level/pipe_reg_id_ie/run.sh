#!/bin/bash
# ── Step 1: Compile ──────────────────────────────────────────
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    -timescale=1ns/1ps \
    +incdir+../common_riscv.sv \
    +incdir+../header_files \
    +incdir+. \
    ../common_riscv.sv/riscv_pkg.sv \
    IdIeRegister.v \
    IdIeRegister_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_hier coverage_exclude.cfg \
    +define+UVM_NO_DPI \
    -o simv_ide \
    -l compile.log
if [ $? -ne 0 ]; then
    echo "ERROR: Compilation failed — check compile.log"
    exit 1
fi

# ── Step 2: Simulate — main regression ───────────────────────
./simv_ide \
    -no_save \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_hier coverage_exclude.cfg \
    -cm_name ide_regression_v1 \
    +UVM_TESTNAME=IdIeRegister_regression_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=50000,NO \
    +ntb_random_seed=1 \
    -l sim.log
if [ $? -ne 0 ]; then
    echo "ERROR: Simulation failed — check sim.log"
    exit 1
fi

# ── Step 2b: Simulate — dump-plusargs branch check ───────────
# Exercises the $test$plusargs("DUMP_FSDB"/"DUMP_VCD") true-path in
# IdIeRegister_tb_top.sv (line 140). The main regression run above never
# passes this plusarg, so it only ever hits the implicit else — this run
# is what closes tb_top branch coverage to 100%. Keep this as a permanent
# step; dropping it will regress branch coverage back to ~83%.
./simv_ide \
    -no_save \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_hier coverage_exclude.cfg \
    -cm_name dump_branch_check \
    +UVM_TESTNAME=IdIeRegister_regression_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=50000,NO \
    +ntb_random_seed=1 \
    +DUMP_VCD \
    -l sim_dump_branch_check.log
if [ $? -ne 0 ]; then
    echo "ERROR: dump_branch_check run failed — check sim_dump_branch_check.log"
    exit 1
fi

# ── Step 3: Coverage Report ──────────────────────────────────
# Wildcard merge so every vdb present contributes — a named single vdb
# here is what silently dropped dump_branch_check before.
urg -dir *.vdb \
    -report coverage_report \
    -format text
echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
