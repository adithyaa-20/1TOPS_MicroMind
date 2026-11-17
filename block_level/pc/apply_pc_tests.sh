#!/bin/bash
# Run inside the pc directory, with Pc_seq_add.sv and Pc_test_add.sv alongside.
set -e
for f in Pc_seq.sv Pc_test.sv Pc_run.sh; do cp $f $f.bak_pre_ext; done

splice() {  # $1 = target, $2 = addition: insert before the final `endif
    python3 - "$1" "$2" <<'PY'
import sys
t, a = sys.argv[1], sys.argv[2]
lines = open(t).read().rstrip().split('\n')
assert lines[-1].strip() == '`endif', 'last line of %s is not `endif' % t
open(t, 'w').write('\n'.join(lines[:-1]) + '\n\n' + open(a).read() + '\n`endif\n')
PY
}
splice Pc_seq.sv  Pc_seq_add.sv
splice Pc_test.sv Pc_test_add.sv

sed -i '/^    Pc_random_test$/a\
    Pc_freeze_all_src_test\
    Pc_buffer_full_all_src_test\
    Pc_freeze_and_full_test\
    Pc_src_pair_test\
    Pc_reset_priority_test\
    Pc_wrap_test\
    Pc_target_pattern_test\
    Pc_freeze_release_test\
    Pc_sequential_run_test\
    Pc_illegal_src_freeze_test\
    Pc_stress_test\
    Pc_extended_test' Pc_run.sh
echo "done: backups are *.bak_pre_ext"
