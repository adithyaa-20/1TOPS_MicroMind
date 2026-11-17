#!/bin/bash
vcs -sverilog -full64 -ntb_opts uvm-1.2 +incdir+.. +incdir+. InstructionDecoder_tb_top.sv InstructionDecoder.v +define+UVM_NO_DPI -timescale=1ns/1ps -debug_access+all -cm line+cond+tgl+branch+assert -cm_dir simv_id.vdb -cm_hier coverage_exclude.cfg -o simv_id -l compile.log 2>&1
if [ $? -ne 0 ]; then echo "Compile FAILED"; grep "^Error" compile.log | head -20; exit 1; fi
for T in InstructionDecoder_walk1_test InstructionDecoder_walk0_test InstructionDecoder_regsweep_test \
         InstructionDecoder_funct_test InstructionDecoder_syscsr_test InstructionDecoder_opsweep_test \
         InstructionDecoder_isa_test InstructionDecoder_randfull_test InstructionDecoder_added_full_test
do
    ./simv_id -cm line+cond+tgl+branch+assert -cm_dir simv_id.vdb -cm_hier coverage_exclude.cfg -cm_name ${T}_v1 \
        +UVM_TESTNAME=${T} +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_${T}.log > /dev/null 2>&1
    echo "== ${T}: $(grep -E 'UVM_ERROR :|UVM_FATAL :' sim_${T}.log | tr -s ' ' | tr '\n' ' ')"
done
urg -dir simv_id.vdb -report coverage_report_added -format both > /dev/null 2>&1
grep -A3 "Total Coverage Summary" coverage_report_added/dashboard.txt
