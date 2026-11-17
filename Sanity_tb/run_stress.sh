#!/bin/bash
# Stress verification + coverage runner for RiscvTop (Sanity_tb directory)
#
# Usage:
#   ./run_stress.sh build                 -> compile simv_arch_test with coverage
#   ./run_stress.sh one <test_name>       -> run one test from the manifest
#   ./run_stress.sh regress               -> run every test in the manifest + pass/fail table
#   ./run_stress.sh report                -> merge coverage (urg) and print summary
#   ./run_stress.sh all                   -> build + regress + report
#
# Manifest (stress_manifest.txt), one test per line, '#' = comment:
#   <name> <imem.hex> <dmem.hex> <sig_start> <sig_end> <tohost_addr> <golden.signature>
# Addresses are hex without 0x. Get them with riscv32-unknown-elf-nm (see runbook Phase 1b/4).
#
# Requires arch_test_tb.sv with the +TOHOST_ADDR fix from runbook Phase 1.

set -u
cd "$(dirname "$0")"

# ---- EDIT THIS: instance name of RiscvTop inside arch_test_tb.sv ----
# check with: grep -n "RiscvTop" arch_test_tb.sv
DUT_INST="${DUT_INST:-arch_test_tb.u_dut}"

MANIFEST="${MANIFEST:-stress_manifest.txt}"
SIMV=./simv_arch_test
COV_DIR=cov/simv.vdb
CM_METRICS="line+cond+fsm+tgl+branch"
RESULTS=stress_results.txt

VCS_SRC="core_memory_pkg.sv imem_model.sv dmem_model.sv \
    PcSrcCtrlUnit.v DataBus_AXI4Lite.v MulDivUnit.v ResultMux.v \
    /home/tops/1TOPS_MicroMind/block_level/alu_unit/AluUnit.v \
    /home/tops/1TOPS_MicroMind/block_level/lsb_clear/LsbClear.v \
    RiscvTop.sv arch_test_tb.sv"

VCS_INCDIRS="+incdir+. \
    +incdir+/home/tops/1TOPS_MicroMind/stage_level/fetch_stage \
    +incdir+/home/tops/1TOPS_MicroMind/stage_level/decode_stage \
    +incdir+/home/tops/1TOPS_MicroMind/stage_level/execute_stage \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/header_files \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/pipe_reg_if_id \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/pipe_reg_id_ie \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/csr_unit \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/trap_handler \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/inst_decoder \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/control_unit \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/reg_file \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/extend_unit \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/hazard-unit \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/pc \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/inst_fetch_unit \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/prefetch_buffer \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/pc_src_ctrl_unit \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/alu_unit \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/data_bus \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/lsb_clear \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/result_mux \
    +incdir+/home/tops/1TOPS_MicroMind/block_level/mul_div_unit"

do_build() {
  echo "=== Writing cov_hier.cfg (DUT = $DUT_INST) ==="
  cat > cov_hier.cfg <<EOF
// Measure RTL only: everything under RiscvTop, not the TB or memory models
+tree $DUT_INST
-module imem_model
-module dmem_model
EOF

  echo "=== Compiling with coverage ==="
  rm -rf simv_arch_test simv_arch_test.daidir csrc cov
  mkdir -p cov
  vcs -full64 -sverilog -timescale=1ns/1ps -debug_access+all \
      -cm $CM_METRICS \
      -cm_line contassign \
      -cm_cond basic+anywidth \
      -cm_hier cov_hier.cfg \
      -cm_dir $COV_DIR \
      -o simv_arch_test \
      $VCS_INCDIRS $VCS_SRC -l compile_arch_test.log
}

run_one() {
  local name="$1" imem="$2" dmem="$3" sigs="$4" sige="$5" tohost="$6" golden="$7"
  mkdir -p logs sigs
  $SIMV -cm $CM_METRICS -cm_dir $COV_DIR -cm_name "$name" \
      +IMEM_HEX="$imem" +DMEM_HEX="$dmem" \
      +SIG_START="$sigs" +SIG_END="$sige" +TOHOST_ADDR="$tohost" \
      +SIGNATURE="sigs/${name}.signature.output" \
      -l "logs/${name}.simv.log" > /dev/null 2>&1

  local tv status ninstr
  tv=$(grep -o "tohost write observed, value=0x[0-9a-fA-F]*" "logs/${name}.simv.log" | tail -1 | sed 's/.*value=//')
  # instructions entering execute (bubbles have op_code_ie=00)
  ninstr=$(grep "PC_CHANGE" "logs/${name}.simv.log" | grep -vc "op_code_ie=00")

  if grep -q "FATAL\|TIMEOUT\|timeout" "logs/${name}.simv.log" || [ -z "$tv" ]; then
    status="HANG/FATAL"
  elif [ "$tv" != "0x00000001" ]; then
    status="FAIL_TOHOST"
  elif [ -n "$golden" ] && [ "$golden" != "-" ] && [ -f "$golden" ]; then
    # optional signature diff when a golden file exists
    if diff -q "sigs/${name}.signature.output" "$golden" > /dev/null; then
      status="PASS"
    else
      status="SIG_MISMATCH"
    fi
  else
    status="PASS"      # tohost==1; trace compare vs Spike still to be added
  fi
  printf "%-45s %-12s tohost=%-12s instrs=%s\n" "$name" "$status" "${tv:-n/a}" "$ninstr" | tee -a "$RESULTS"
}

do_one() {
  local want="$1"
  local line
  line=$(grep -v '^\s*#' "$MANIFEST" | awk -v n="$want" '$1==n')
  [ -z "$line" ] && { echo "Test '$want' not in $MANIFEST"; exit 1; }
  # shellcheck disable=SC2086
  run_one $line
}

do_regress() {
  [ -x "$SIMV" ] || { echo "Run './run_stress.sh build' first"; exit 1; }
  [ -f "$MANIFEST" ] || { echo "Missing $MANIFEST"; exit 1; }
  : > "$RESULTS"
  echo "=== Regression: $(date) ==="
  while read -r line; do
    case "$line" in ''|\#*) continue ;; esac
    # shellcheck disable=SC2086
    run_one $line
  done < "$MANIFEST"
  echo "-----------------------------------------------"
  echo "PASS: $(grep -c ' PASS ' $RESULTS)   TOTAL: $(wc -l < $RESULTS)"
  awk -F'instrs=' '{s+=$2} END{print "Total executed instructions:", s}' $RESULTS
}

do_report() {
  echo "=== Merging coverage ==="
  urg -full64 -dir $COV_DIR -dbname cov/merged \
      -report cov_report -format both -show tests
  echo
  echo "Dashboard : cov_report/dashboard.html"
  echo "Module view: cov_report/modlist.html"
  echo "GUI        : verdi -cov -covdir cov/merged.vdb &"
  [ -f cov_report/dashboard.txt ] && sed -n '1,40p' cov_report/dashboard.txt
}

case "${1:-}" in
  build)   do_build ;;
  one)     do_one "${2:?test name required}" ;;
  regress) do_regress ;;
  report)  do_report ;;
  all)     do_build; do_regress; do_report ;;
  *) echo "Usage: $0 {build|one <test>|regress|report|all}"; exit 1 ;;
esac
