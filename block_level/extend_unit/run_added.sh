#!/usr/bin/bash
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv +incdir+. \
    ../common_riscv.sv/riscv_pkg.sv extend_unit_tb_top.sv \
    -debug_access+all -cm line+cond+fsm+tgl+branch+assert -cm_hier cov.cfg \
    +define+UVM_NO_DPI -o simv_ext -l compile.log
if [ $? -ne 0 ]; then echo "Compile FAILED"; grep -E "^Error" compile.log | head -20; exit 1; fi
for T in extend_unit_walk1_test extend_unit_walk0_test extend_unit_dontcare_test \
         extend_unit_srcsweep_test extend_unit_srcpair_test extend_unit_boundary_test \
         extend_unit_undefzero_test extend_unit_randundef_test extend_unit_added_full_test
do
    ./simv_ext -cm line+cond+fsm+tgl+branch+assert -cm_name ${T}_v1 \
        +UVM_TESTNAME=${T} +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=50000000,YES -l sim_${T}.log
    echo "== ${T}: $(grep -E 'UVM_ERROR :|UVM_FATAL :' sim_${T}.log | tr -s ' ' | tr '\n' ' ')"
done
urg -dir simv_ext.vdb -format both -report coverage_report_added > /dev/null 2>&1
grep -A3 "Total Coverage Summary" coverage_report_added/dashboard.txt
