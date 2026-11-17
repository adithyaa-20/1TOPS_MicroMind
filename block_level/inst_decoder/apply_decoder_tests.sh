#!/bin/bash
set -e
[ -f InstructionDecoder_seq_add.sv ] && [ -f InstructionDecoder_test_add.sv ] || { echo "add files missing"; exit 1; }
cp InstructionDecoder_seq.sv  InstructionDecoder_seq.sv.bak_pre_ext
cp InstructionDecoder_test.sv InstructionDecoder_test.sv.bak_pre_ext
python3 - <<'PY'
for tgt, add in (('InstructionDecoder_seq.sv',  'InstructionDecoder_seq_add.sv'),
                 ('InstructionDecoder_test.sv', 'InstructionDecoder_test_add.sv')):
    lines = open(tgt).read().rstrip().split('\n')
    assert lines[-1].lstrip().startswith('`endif'), 'last line of %s is not `endif' % tgt
    open(tgt, 'w').write('\n'.join(lines[:-1]) + '\n\n' + open(add).read() + '\n' + lines[-1] + '\n')
PY
echo "done: backups are *.bak_pre_ext"
