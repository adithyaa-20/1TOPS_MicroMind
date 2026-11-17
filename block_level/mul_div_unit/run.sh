#!/bin/bash
# ============================================================
# run.sh — compile once, run every MulDivUnit test, merge coverage
#          (code coverage + functional covergroups), print a
#          per-test PASS/FAIL table and the dashboard.
#
# Usage:
#   ./run.sh                                        # all 44 tests
#   ./run.sh MulDivUnit_mul_result_test MulDivUnit_reset_mul_test   # only named tests
#   SEED=7 ./run.sh                                 # change random seed (default 1)
#   TXNS=200 ./run.sh                               # override n_txns  (+UVM_TESTCOUNT)
#   EXTRA=100 ./run.sh                              # override extra bulk traffic of old tests (+UVM_EXTRA)
# ============================================================

SEED=${SEED:-1}
VDB=simv_muldiv.vdb
LOGDIR=logs
SUMMARY=test_summary.txt
CM_FLAGS="line+cond+fsm+tgl+branch+assert"            # simulation/compile metrics (no 'group' here)
URG_METRICS="line+cond+fsm+tgl+branch+assert+group"   # 'group' = functional coverage, valid in urg only

ALL_TESTS=(
  # ---- old tests (1-15) ----
  MulDivUnit_sanity_test
  MulDivUnit_directed_test
  MulDivUnit_reset_mid_op_test
  MulDivUnit_backtoback_test
  MulDivUnit_pure_rand_test
  MulDivUnit_rand_test
  MulDivUnit_div_test
  MulDivUnit_mul_test
  MulDivUnit_corner_test
  MulDivUnit_error_test
  MulDivUnit_stress_test
  MulDivUnit_regression_test
  MulDivUnit_coverage_boost_test
  MulDivUnit_final_fix_test
  MulDivUnit_hold_req_isolated_test
  # ---- new tests (16-44) ----
  MulDivUnit_mul_result_test
  MulDivUnit_mulh_result_test
  MulDivUnit_mulu_result_test
  MulDivUnit_mulsu_result_test
  MulDivUnit_div_signed_result_test
  MulDivUnit_div_unsigned_result_test
  MulDivUnit_rem_signed_result_test
  MulDivUnit_rem_unsigned_result_test
  MulDivUnit_mul_shortcut_test
  MulDivUnit_div_shortcut_test
  MulDivUnit_div_unsigned_shortcut_test
  MulDivUnit_div_signed_shortcut_test
  MulDivUnit_mul_iteration_test
  MulDivUnit_div_iteration_test
  MulDivUnit_mul_bit_pattern_test
  MulDivUnit_div_bit_pattern_test
  MulDivUnit_md_req_once_test
  MulDivUnit_hold_instruction_test
  MulDivUnit_back_to_back_opcode_test
  MulDivUnit_operand_latching_test
  MulDivUnit_idle_transition_test
  MulDivUnit_reset_idle_test
  MulDivUnit_reset_mul_test
  MulDivUnit_reset_div_test
  MulDivUnit_reset_shortcut_test
  MulDivUnit_result_stability_test
  MulDivUnit_invalid_alu_ctrl_test
  MulDivUnit_recovery_after_invalid_test
  MulDivUnit_same_instruction_reissue_test
)

if [ $# -gt 0 ]; then TESTS=("$@"); else TESTS=("${ALL_TESTS[@]}"); fi

# ------------------------------------------------------------
# 1. Clean + compile (once)
# ------------------------------------------------------------
printf '+tree MulDivUnit_tb_top.dut\nassert -module uvm_pkg\n' > coverage_exclude.cfg
rm -rf $VDB simv_muldiv coverage_report urgReport $LOGDIR $SUMMARY compile.log
mkdir -p $LOGDIR

vcs -sverilog -full64 -ntb_opts uvm-1.2 +incdir+. -timescale=1ns/1ps \
    +define+UVM_NO_DPI \
    -debug_access+all \
    -debug_region+cell+encrypt \
    -cm $CM_FLAGS \
    -cm_dir $VDB -cm_hier coverage_exclude.cfg \
    -o simv_muldiv \
    MulDivUnit.v MulDivUnit_tb_top.sv \
    -l compile.log 2>&1

VCS_RC=$?
# VCS can return 0 even when it reports errors and builds no simv, so check
# the exit code, the log, AND that the executable exists.
if [ $VCS_RC -ne 0 ] || [ ! -x ./simv_muldiv ] || grep -qE "^Error-" compile.log; then
    echo "Compilation FAILED"
    grep -E -A4 "^Error-" compile.log
    exit 1
fi
echo "=== Compile OK ==="

# ------------------------------------------------------------
# 2. Run every test (own log + own coverage database name)
# ------------------------------------------------------------
EXTRA_ARGS=""
[ -n "$TXNS"  ] && EXTRA_ARGS="$EXTRA_ARGS +UVM_TESTCOUNT=$TXNS"
[ -n "$EXTRA" ] && EXTRA_ARGS="$EXTRA_ARGS +UVM_EXTRA=$EXTRA"

declare -A RES PASSN LATF UVMERR SVAERR
NPASS=0; NFAIL=0

for t in "${TESTS[@]}"; do
    log=$LOGDIR/$t.log
    printf "Running %-45s ... " "$t"

    ./simv_muldiv -no_save -cm $CM_FLAGS \
        -cm_dir $VDB -cm_hier coverage_exclude.cfg -cm_name "$t" \
        +UVM_TESTNAME=$t +UVM_VERBOSITY=UVM_LOW \
        +UVM_TIMEOUT=2000000000,YES +ntb_random_seed=$SEED $EXTRA_ARGS \
        -l $log > /dev/null 2>&1
    rc=$?

    # UVM report summary counters
    uerr=$(grep -E "^UVM_ERROR *:"  $log | tail -1 | awk '{print $NF}')
    ufat=$(grep -E "^UVM_FATAL *:"  $log | tail -1 | awk '{print $NF}')
    # SVA failures ($error from A01..A13 etc.)
    sva=$(grep -cE "^Error:|[Aa]ssertion .* failed" $log)
    # Scoreboard line:
    #   Results : PASS=%0d FAIL=%0d | Latency: PASS=%0d FAIL=%0d | Reset-skipped=%0d
    sbline=$(grep -E "Results : PASS=" $log | tail -1)
    spass=$(echo "$sbline" | sed -n 's/.*Results : PASS=\([0-9]*\) FAIL=\([0-9]*\).*/\1/p')
    sfail=$(echo "$sbline" | sed -n 's/.*Results : PASS=\([0-9]*\) FAIL=\([0-9]*\).*/\2/p')
    lfail=$(echo "$sbline" | sed -n 's/.*Latency: PASS=\([0-9]*\) FAIL=\([0-9]*\).*/\2/p')
    uerr=${uerr:-NA}; ufat=${ufat:-NA}
    spass=${spass:-0}; sfail=${sfail:-NA}; lfail=${lfail:-NA}

    status=PASS
    grep -q "UVM Report Summary" $log   || status="FAIL(no-summary/crash)"
    [ "$uerr"  != "0" ]                 && status="FAIL"
    [ "$ufat"  != "0" ]                 && status="FAIL"
    [ "$sfail" != "0" ]                 && status="FAIL"
    [ "$lfail" != "0" ]                 && status="FAIL"
    [ "$sva"   != "0" ]                 && status="FAIL"
    [ "$spass" -eq 0 ] 2>/dev/null      && status="FAIL(no-txns)"
    [ $rc -ne 0 ]                       && status="FAIL(rc=$rc)"

    RES[$t]=$status; PASSN[$t]=$spass; LATF[$t]=$lfail
    UVMERR[$t]="$uerr/$ufat"; SVAERR[$t]=$sva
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
echo "==========================================================================================="
echo " TEST RESULTS  (seed=$SEED)"
echo "==========================================================================================="
printf "%-45s %-8s %9s %9s %9s %8s\n" "TEST" "STATUS" "SB_PASS" "LAT_FAIL" "UVM_E/F" "SVA_ERR"
echo "-------------------------------------------------------------------------------------------"
for t in "${TESTS[@]}"; do
    printf "%-45s %-8s %9s %9s %9s %8s\n" "$t" "${RES[$t]}" "${PASSN[$t]}" "${LATF[$t]}" "${UVMERR[$t]}" "${SVAERR[$t]}"
done
echo "-------------------------------------------------------------------------------------------"
echo " TOTAL: ${#TESTS[@]}   PASSED: $NPASS   FAILED: $NFAIL"
if [ $NFAIL -ne 0 ]; then
    echo ""
    echo " FAILED TESTS (see $LOGDIR/<test>.log):"
    for t in "${TESTS[@]}"; do
        [ "${RES[$t]}" != "PASS" ] && echo "   - $t : ${RES[$t]}"
    done
fi
echo "==========================================================================================="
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
    grep -E "SCORE|cg_muldiv|cg_reset|Group|GROUP|^ *[0-9.]+ +[0-9]+ +[0-9]+" coverage_report/groups.txt | head -40
else
    echo "WARNING: coverage_report/groups.txt was not generated -> no covergroup data in the database."
    echo "  Check: (1) logs/urg.log for errors,"
    echo "         (2) MulDivUnit_env.sv connects agent.ap to the coverage subscriber,"
    echo "         (3) try removing '-cm_hier coverage_exclude.cfg' from the compile and simv lines."
fi

echo ""
echo "Full HTML report : coverage_report/dashboard.html"
echo "Covergroup detail: coverage_report/groups.txt"
echo "Per-test logs    : $LOGDIR/    Summary: $SUMMARY"

[ $NFAIL -eq 0 ] && exit 0 || exit 1
