
Gen manifest · SH
#!/bin/bash
# Convert every riscv-dv ELF to IMEM/DMEM hex and write stress_manifest.txt
# Run from ~/1TOPS_MicroMind/Sanity_tb
#
# Usage: ./gen_manifest.sh [elf_dir]
#   elf_dir defaults to the newest ~/1TOPS_MicroMind/riscv-dv/out_*/asm_test
 
set -u
cd "$(dirname "$0")"
 
ELF_DIR="${1:-$(ls -d ~/1TOPS_MicroMind/riscv-dv/out_*/asm_test 2>/dev/null | tail -1)}"
OUT=stress_hex
MANIFEST=stress_manifest.txt
IMEM_DEPTH=524288      # words, from arch_test_tb.sv
DMEM_DEPTH=32768       # words, from arch_test_tb.sv
DMEM_BASE=00200000     # from link.ld / arch_test_tb.sv
 
[ -d "$ELF_DIR" ] || { echo "ELF dir not found: $ELF_DIR"; exit 1; }
mkdir -p "$OUT"
: > "$MANIFEST"
echo "# name imem.hex dmem.hex sig_start sig_end tohost golden(-=none)" >> "$MANIFEST"
echo "Using ELFs from: $ELF_DIR"
 
bin2hex() {   # $1=bin  -> stdout: one 32-bit LE word per line
python3 - "$1" <<'EOF'
import sys,struct
d=open(sys.argv[1],'rb').read(); d+=b'\0'*(-len(d)%4)
for i in range(0,len(d),4): print('%08x'%struct.unpack('<I',d[i:i+4])[0])
EOF
}
 
ok=0; bad=0
for elf in "$ELF_DIR"/*.o; do
  n=$(basename "$elf" .o)
  tohost=$(riscv32-unknown-elf-nm "$elf" | awk '/ tohost$/{print $1}')
  if [ -z "$tohost" ]; then echo "SKIP  $n (no tohost symbol)"; bad=$((bad+1)); continue; fi
  if [ "$tohost" != "$DMEM_BASE" ]; then
    echo "WARN  $n tohost=$tohost != DMEM_BASE=$DMEM_BASE (TB word index will be off)"
  fi
 
  riscv32-unknown-elf-objcopy -O binary -j .text  "$elf" "$OUT/$n.imem.bin"
  riscv32-unknown-elf-objcopy -O binary -R .text  "$elf" "$OUT/$n.dmem.bin"
  bin2hex "$OUT/$n.imem.bin" > "$OUT/$n.imem.hex"
  bin2hex "$OUT/$n.dmem.bin" > "$OUT/$n.dmem.hex"
  rm -f "$OUT/$n.imem.bin" "$OUT/$n.dmem.bin"
 
  il=$(wc -l < "$OUT/$n.imem.hex"); dl=$(wc -l < "$OUT/$n.dmem.hex")
  if [ "$il" -gt "$IMEM_DEPTH" ] || [ "$dl" -gt "$DMEM_DEPTH" ]; then
    echo "SKIP  $n image too big (imem=$il dmem=$dl words)"; bad=$((bad+1)); continue
  fi
 
  # riscv-dv has no begin/end_signature: pass tohost for both (signature unused)
  echo "$n $OUT/$n.imem.hex $OUT/$n.dmem.hex $tohost $tohost $tohost -" >> "$MANIFEST"
  printf "OK    %-45s imem=%-6d dmem=%-6d tohost=%s\n" "$n" "$il" "$dl" "$tohost"
  ok=$((ok+1))
done
 
echo "------------------------------------------------"
echo "Manifest: $MANIFEST   ok=$ok skipped=$bad"
 
Claude finished the response

