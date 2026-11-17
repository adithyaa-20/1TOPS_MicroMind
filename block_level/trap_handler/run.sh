#!/bin/bash
# ============================================================
# run.sh — compile once, run every TrapHandler test, merge coverage
#          (code coverage + functional covergroups), print a
#          per-test PASS/FAIL table and the dashboard.
#
# Usage:
#   ./run.sh                                  # all 35 th_* tests + TrapHandler_full_test
#   ./run.sh th_ie_trap_test th_mtval_test    # only the named tests
#   SEED=7 ./run.sh                           # change the random seed (default 1)
#   TXNS=5000 ./run.sh                        # override the 25k random transaction count
#   SKIP_FULL=1 ./run.sh                      # skip TrapHandler_full_test
# ============================================================

SEED=${SEED:-1}
VDB=simv_trap.vdb
LOGDIR=logs
SUMMARY=test_summary.txt
CM_FLAGS="line+cond+tgl+branch+assert"          # simulation/compile metrics (no 'group' here)
URG_METRICS="line+cond+tgl+branch+assert+group" # 'group' = functional coverage, valid in urg only

ALL_TESTS=(
  th_no_trap_test
  th_instruction_access_fault_test
  th_illegal_instruction_test
  th_load_misaligned_test
  th_store_misaligned_test
  th_load_store_fault_test
  th_instruction_misaligned_test
  th_ecall_ebreak_test
  th_external_irq_test
  th_timer_irq_test
  th_software_irq_test
  th_global_irq_mask_test
  th_individual_irq_mask_test
  th_wrong_irq_enable_test
  th_irq_enable_cross_test
  th_external_timer_priority_test
  th_external_software_priority_test
  th_timer_software_priority_test
  th_all_irq_priority_test
  th_irq_exception_priority_test
  th_instruction_fault_priority_test
  th_illegal_exception_priority_test
  th_load_store_misaligned_priority_test
  th_load_store_fault_priority_test
  th_ecall_ebreak_priority_test
  th_all_exception_priority_test
  th_pc_selection_test
  th_mtval_test
  th_distinct_pc_values_test
  th_trap_code_test
  th_ie_trap_test
  th_trap_output_consistency_test
  th_boundary_value_test
  th_toggle_coverage_test
  th_random_combination_test
)
[ -z "$SKIP_FULL" ] && ALL_TESTS+=(TrapHandler_full_test)

if [ $# -gt 0 ]; then TESTS=("$@"); else TESTS=("${ALL_TESTS[@]}"); fi

# ------------------------------------------------------------
# 1. Clean + compile (once)
# ------------------------------------------------------------
printf '+tree TrapHandler_tb_top.dut\nassert -module uvm_pkg\n' > coverage_exclude.cfg
rm -rf $VDB simv_trap coverage_report urgReport $LOGDIR $SUMMARY compile.log
mkdir -p $LOGDIR

vcs -sverilog -full64 -ntb_opts uvm-1.2 +incdir+. -timescale=1ns/1ps \
    -debug_access+all \
    -cm $CM_FLAGS \
    -cm_dir $VDB -cm_hier coverage_exclude.cfg \
    -o simv_trap \
    TrapHandler.v TrapHandler_assertion.sv TrapHandler_if.sv TrapHandler_tb_top.sv \
    +define+UVM_NO_DPI -l compile.log 2>&1

if [ $? -ne 0 ]; then
    echo "Compilation FAILED"
    grep -E "^Error" compile.log
    exit 1
fi
echo "=== Compile OK ==="

# ------------------------------------------------------------
# 2. Run every test (own log + own coverage database name)
# ------------------------------------------------------------
EXTRA=""
[ -n "$TXNS" ] && EXTRA="+TH_TXNS=$TXNS"

declare -A RES PASSN UVMERR SVAERR
NPASS=0; NFAIL=0

for t in "${TESTS[@]}"; do
    log=$LOGDIR/$t.log
    printf "Running %-42s ... " "$t"

    ./simv_trap -cm $CM_FLAGS \
        -cm_dir $VDB -cm_hier coverage_exclude.cfg -cm_name "$t" \
        +UVM_TESTNAME=$t +UVM_VERBOSITY=UVM_LOW \
        +UVM_TIMEOUT=500000000,YES +ntb_random_seed=$SEED $EXTRA \
        -l $log > /dev/null 2>&1
    rc=$?

    uerr=$(grep -E "^UVM_ERROR *:"  $log | tail -1 | awk '{print $NF}')
    ufat=$(grep -E "^UVM_FATAL *:"  $log | tail -1 | awk '{print $NF}')
    sva=$(grep -cE "^Error:|[Aa]ssertion .* failed" $log)
    spass=$(grep -E "^ +PASS : [0-9]+" $log | tail -1 | awk '{print $3}')
    sfail=$(grep -E "^ +FAIL : [0-9]+" $log | tail -1 | awk '{print $3}')
    uerr=${uerr:-NA}; ufat=${ufat:-NA}; spass=${spass:-0}; sfail=${sfail:-NA}

    status=PASS
    grep -q "UVM Report Summary" $log   || status="FAIL(no-summary/crash)"
    [ "$uerr"  != "0" ]                 && status="FAIL"
    [ "$ufat"  != "0" ]                 && status="FAIL"
    [ "$sfail" != "0" ]                 && status="FAIL"
    [ "$sva"   != "0" ]                 && status="FAIL"
    [ "$spass" -eq 0 ] 2>/dev/null      && status="FAIL(no-txns)"
    [ $rc -ne 0 ]                       && status="FAIL(rc=$rc)"

    RES[$t]=$status; PASSN[$t]=$spass; UVMERR[$t]="$uerr/$ufat"; SVAERR[$t]=$sva
    if [ "$status" = "PASS" ]; then NPASS=$((NPASS+1)); echo "PASS"
    else NFAIL=$((NFAIL+1)); echo "$status"; fi
done

# ------------------------------------------------------------
# 3. Merge coverage; 'group' (functional) is requested HERE
# ------------------------------------------------------------
urg -dir $VDB -report coverage_report -format both \
    -metric $URG_METRICS > $LOGDIR/urg.log 2>&1

# ------------------------------------------------------------
# 4. Per-test result table
# ------------------------------------------------------------
{
echo "============================================================================="
echo " TEST RESULTS  (seed=$SEED)"
echo "============================================================================="
printf "%-42s %-8s %10s %10s %8s\n" "TEST" "STATUS" "SB_PASS" "UVM_E/F" "SVA_ERR"
echo "-----------------------------------------------------------------------------"
for t in "${TESTS[@]}"; do
    printf "%-42s %-8s %10s %10s %8s\n" "$t" "${RES[$t]}" "${PASSN[$t]}" "${UVMERR[$t]}" "${SVAERR[$t]}"
done
echo "-----------------------------------------------------------------------------"
echo " TOTAL: ${#TESTS[@]}   PASSED: $NPASS   FAILED: $NFAIL"
if [ $NFAIL -ne 0 ]; then
    echo ""
    echo " FAILED TESTS (see $LOGDIR/<test>.log):"
    for t in "${TESTS[@]}"; do
        [ "${RES[$t]}" != "PASS" ] && echo "   - $t : ${RES[$t]}"
    done
fi
echo "============================================================================="
} | tee $SUMMARY

# ------------------------------------------------------------
# 5. Coverage dashboard (merged) + functional coverage summary
# ------------------------------------------------------------
echo ""
echo "============================================"
echo " Coverage Dashboard (merged)"
echo "============================================"
cat coverage_report/dashboard.txt

echo ""
echo "============================================"
echo " Functional Coverage (covergroup) summary"
echo "============================================"
if [ -f coverage_report/groups.txt ]; then
    grep -E "SCORE|TrapHandler_cg|Group|GROUP|^ *[0-9.]+ +[0-9]+ +[0-9]+" coverage_report/groups.txt | head -40
else
    echo "WARNING: coverage_report/groups.txt was not generated -> no covergroup data in the database."
    echo "  Check: (1) logs/urg.log for errors,"
    echo "         (2) TrapHandler_env.sv connects monitor.ap to the coverage subscriber,"
    echo "         (3) try removing '-cm_hier coverage_exclude.cfg' from the compile and simv lines."
fi

echo ""
echo "Full HTML report : coverage_report/dashboard.html"
echo "Covergroup detail: coverage_report/groups.txt"
echo "Per-test logs    : $LOGDIR/    Summary: $SUMMARY"

[ $NFAIL -eq 0 ] && exit 0 || exit 1
