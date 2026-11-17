#!/bin/bash
set -e
[ -f extend_unit_seq_add.sv ] && [ -f extend_unit_test_add.sv ] || { echo "add files missing"; exit 1; }
cp extend_unit_sequences.sv extend_unit_sequences.sv.bak_pre_ext
cp extend_unit_test.sv      extend_unit_test.sv.bak_pre_ext
python3 - <<'PY'
for tgt, add in (('extend_unit_sequences.sv', 'extend_unit_seq_add.sv'),
                 ('extend_unit_test.sv',      'extend_unit_test_add.sv')):
    lines = open(tgt).read().rstrip().split('\n')
    assert lines[-1].lstrip().startswith('`endif'), 'last line of %s is not `endif' % tgt
    open(tgt, 'w').write('\n'.join(lines[:-1]) + '\n\n' + open(add).read() + '\n' + lines[-1] + '\n')
PY
echo "done: backups are *.bak_pre_ext"
