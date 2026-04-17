#!/usr/bin/bash

# ── Step 1: Compile ──────────────────────────────────────────
# The '-cm_hier cov.cfg' flag tells VCS to ONLY grade your RTL
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv \
    +incdir+. \
    ../common_riscv.sv/riscv_pkg.sv \
    extend_unit_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_hier cov.cfg \
    +define+UVM_NO_DPI \
    -o simv_ext \
    -l compile.log

# ── Step 2: Simulate ─────────────────────────────────────────
# Fixed the timeout syntax (+UVM_TIMEOUT=50000000,YES)
./simv_ext \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_name extend_unit_full_v1 \
    +UVM_TESTNAME=extend_unit_full_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=50000000,YES \
    -l sim.log

# ── Step 3: Coverage Report ──────────────────────────────────
# '-instance' focuses the final score ONLY on your hardware block
urg -dir simv_ext.vdb \
    -instance extend_unit_tb_top.u_extend_unit \
    -report coverage_report \
    -format text

echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
