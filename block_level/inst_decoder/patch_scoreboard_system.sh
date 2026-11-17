#!/bin/bash
set -e
cp InstructionDecoder_scoreboard.sv InstructionDecoder_scoreboard.sv.bak_pre_sys
python3 - <<'PY'
import re
f = 'InstructionDecoder_scoreboard.sv'
s = open(f).read()
pat = r"(`OPCODE_SYSTEM\) begin[ \t]*\n)([ \t]*)(fn_3 = inst_out\[14:12\];)"
s, n = re.subn(pat, lambda m: m.group(1) + m.group(2) + "op_code = inst_out[6:0];\n" + m.group(2) + m.group(3), s, count=1)
assert n == 1, 'SYSTEM branch not found'
open(f, 'w').write(s)
print('patched')
PY
