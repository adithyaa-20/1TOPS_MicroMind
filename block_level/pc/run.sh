#!/usr/bin/bash

vcs -full64 -sverilog top.sv -debug_access+all \
-cm line+cond+fsm+tgl+branch+assert \
+incdir+/mnt/tools/uvm/uvm-1.2/src \
+define+UVM_NO_DPI \
-ntb_opts uvm-1.2 \
-l compile.log

./simv -cm line+cond+fsm+tgl+branch+assert \
+UVM_TESTNAME=pc_all_tests_test \
-l sim.log
