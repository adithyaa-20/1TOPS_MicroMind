#!/bin/bash
# Run inside data_bus with DataBus_seq_add.sv and DataBus_test_add.sv alongside.
set -e
for f in DataBus_AXI4Lite_seq.sv DataBus_AXI4Lite_test.sv run.sh; do cp $f $f.bak_pre_ext; done

# sequences: insert before the final `endif of the seq file
python3 - <<'PY'
t = 'DataBus_AXI4Lite_seq.sv'
lines = open(t).read().rstrip().split('\n')
assert lines[-1].strip() == '`endif', 'last line of %s is not `endif' % t
open(t, 'w').write('\n'.join(lines[:-1]) + '\n\n' + open('DataBus_seq_add.sv').read() + '\n`endif\n')
PY

# tests: append at end of the test file (same place cond_closure_test already lives)
cat DataBus_test_add.sv >> DataBus_AXI4Lite_test.sv

# run.sh: new step before the coverage report
python3 - <<'PY'
s = open('run.sh', encoding='utf-8').read()
marker = '# ── Step 3: Coverage Report'
assert marker in s, 'Step 3 marker not found in run.sh'
block = '''# ── Step 2h: Added functionality tests ───────────────────────
for T in op_pair_matrix_test reserved_funct3_test addr_walking_test \\
         store_data_pattern_test error_all_sizes_test latency_extremes_test \\
         load_extract_matrix_test idle_quiet_test error_stress_test \\
         reset_read_data_test reset_write_resp_test reset_fault_test \\
         databus_extended_test
do
    ./simv_databus -no_save -cm line+cond+fsm+tgl+branch+assert \\
        -cm_name ${T}_v1 +UVM_TESTNAME=${T} \\
        +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_${T}.log
    if [ $? -ne 0 ]; then echo "ERROR: ${T} failed"; exit 1; fi
    grep -E "UVM_ERROR :|UVM_FATAL :" sim_${T}.log
done

'''
open('run.sh', 'w', encoding='utf-8').write(s.replace(marker, block + marker, 1))
PY
echo "done: backups are *.bak_pre_ext"
