#!/bin/bash
# Compile, then run ONLY the added tests (no coverage report, sign-off dirs untouched).
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv +incdir+../header_files +incdir+. \
    ../common_riscv.sv/riscv_pkg.sv \
    DataBus_AXI4Lite.v DataBus_AXI4Lite_assertion.sv DataBus_AXI4Lite_tb_top.sv \
    -debug_access+all -cm line+cond+fsm+tgl+branch+assert -cm_hier coverage_exclude.cfg \
    +define+UVM_NO_DPI -o simv_databus -l compile.log
if [ $? -ne 0 ]; then echo "Compile FAILED"; grep -E "^Error" compile.log | head -20; exit 1; fi
for T in op_pair_matrix_test reserved_funct3_test addr_walking_test \
         store_data_pattern_test error_all_sizes_test latency_extremes_test \
         load_extract_matrix_test idle_quiet_test error_stress_test \
         reset_read_data_test reset_write_resp_test reset_fault_test \
         databus_extended_test
do
    ./simv_databus -no_save -cm line+cond+fsm+tgl+branch+assert \
        -cm_name ${T}_v1 +UVM_TESTNAME=${T} \
        +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_${T}.log
    echo "== ${T}: $(grep -E 'UVM_ERROR :|UVM_FATAL :' sim_${T}.log | tr -s ' ' | tr '\n' ' ')"
done
