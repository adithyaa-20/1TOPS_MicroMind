#!/bin/bash
# ============================================================
# run.sh — compile once, run every CsrUnit test, merge coverage
#          (code coverage + functional covergroups), print a
#          per-test PASS/FAIL table and the dashboard.
#
# Usage:
#   ./run.sh                                       # all 81 tests
#   ./run.sh test_tc02_mstatus_write test_tc13_mret   # only the named tests
#   SEED=7 ./run.sh                                # change random seed (default 1)
#   SKIP_REGR=1 ./run.sh                           # skip the 5 combined regression
#                                                  # tests (they repeat the single tests)
# ============================================================

SEED=${SEED:-1}
VDB=simv_ext.vdb
SIMV=simv_ext
LOGDIR=logs
SUMMARY=test_summary.txt
CM_FLAGS="line+cond+fsm+tgl+branch+assert"            # simulation/compile metrics (no 'group' here)
URG_METRICS="line+cond+fsm+tgl+branch+assert+group"   # 'group' = functional coverage, valid in urg only

# CsrUnit_tb_top.sv `includes the UVM env, sequences, tests and assertions.
# Only the DUT and the tb_top are passed to VCS.
SRC_FILES="CsrUnit.v CsrUnit_tb_top.sv"

# ---------------- single tests (76) ----------------
SINGLE_TESTS=(
  # 5.1 sanity
  test_tc01_sanity_reset
  # 5.2 directed
  test_tc02_mstatus_write
  test_tc03_mie_set
  test_tc04_mie_clear
  test_tc05_mtvec_direct
  test_tc06_mtvec_vectored
  test_tc07_mtvec_reserved_block
  test_tc08_mepc_alignment
  test_tc09_mscratch_rw
  test_tc10_mip_readonly
  test_tc11_trapentry_exception
  test_tc12_trapentry_interrupt
  test_tc13_mret
  test_tc14_trappc_direct
  test_tc15_trappc_vectored_irq
  test_tc16_trappc_vectored_exception
  test_tc17_csr_op_noop
  test_tc18_irq_lines_mip
  test_tc19_priority_trap_over_write
  test_tc20_priority_mret_over_write
  test_tc21_priority_trap_over_mret
  # 5.3 random
  test_tc22_random_unconstrained
  test_tc23_random_unconstrained_50k
  # 5.4 constrained random
  test_tc24_crand_round_robin
  test_tc25_crand_trap_heavy
  test_tc26_crand_irq_pattern
  test_tc27_crand_mtvec_mode_toggle
  test_tc28_crand_priority_storm
  test_tc29_crand_mie_gate
  # 5.5 corner
  test_tc30_corner_reset_mid_trap
  test_tc31_corner_allcsr_allones
  test_tc32_corner_mtvec_maxbase
  test_tc33_corner_mtvec_vectored_maxcause
  test_tc34_corner_mcause_interrupt_bit
  test_tc35_corner_mepc_zero_pc
  test_tc36_corner_consecutive_traps
  test_tc37_corner_mret_without_prior_trap
  test_tc38_corner_unimplemented_csr
  # 5.6 error / illegal
  test_tc39_illegal_simult_excp_interrupt
  test_tc40_illegal_funct3_default
  test_tc41_illegal_mip_write_attempt
  test_tc42_illegal_alloutputs_noxz
  # 5.7 stress
  test_tc43_stress_rapid_csr_cycle
  test_tc44_stress_trap_mret_chain
  test_tc45_stress_irq_flapping
  test_tc46_stress_max_duration
  # coverage closure
  test_tc47_toggle_unused_addr_bits
  test_tc48_noop_cross_closure
  # mux tests
  test_mux_tc17_imm0_write_rd1
  test_mux_tc18_imm1_write_zimm_max
  test_mux_tc19_imm1_zero_zimm
  test_mux_tc20_imm1_set_zimm
  test_mux_tc21_imm1_clear_zimm
  test_mux_tc22_imm0_vs_imm1_same_result
  test_mux_tc23_imm1_all_zimm_values
  test_mux_tc24_toggle_between_ops
  test_mux_tc29_crand_all_zimm
  test_mux_tc35_corner_maxzimm_allones_rd1
  test_mux_tc36_corner_maxrd1_zerozimm
  test_mux_tc37_corner_toggle_at_reset
  test_mux_tc38_corner_imm1_during_trap
  test_mux_tc44_illegal_upper_rd1_ignored
  test_mux_tc49_stress_toggle_fullspeed
  # rev3: counters / mstatus WARL / direct-only mtvec / long mixed random
  test_tc50_cnt_reset_values
  test_tc51_mcycle_free_run
  test_tc52_minstret_commit
  test_tc53_mcycle_write
  test_tc54_minstret_write
  test_tc55_cnt_rollover
  test_tc56_cnt_write_priority
  test_tc57_cnt_set_clear
  test_tc58_cnt_trap_reset
  test_tc59_mstatus_mpp_warl
  test_tc60_mtvec_direct_only
  test_tc61_mixed_random_5k
  test_tc62_cnt_random_10k
)

# ---------------- combined regressions (5) ----------------
# These re-run the single tests above inside one simulation.
REGR_TESTS=(
  csr_regression_test
  csr_mux_regression_test
  csr_cnt_regression_test
  csr_regression_test_rev2
  csr_regression_test_rev3
)

ALL_TESTS=("${SINGLE_TESTS[@]}")
[ -z "$SKIP_REGR" ] && ALL_TESTS+=("${REGR_TESTS[@]}")

if [ $# -gt 0 ]; then TESTS=("$@"); else TESTS=("${ALL_TESTS[@]}"); fi

# ------------------------------------------------------------
# 0. Check that every source file exists (clear error up front)
# ------------------------------------------------------------
MISSING=0
for f in $SRC_FILES; do
    if [ ! -f "$f" ]; then echo "ERROR: source file not found: $f"; MISSING=1; fi
done
[ $MISSING -ne 0 ] && { echo "Fix SRC_FILES at the top of run.sh (run from: $(pwd))"; exit 1; }

# ------------------------------------------------------------
# 1. Clean + compile (once)
# ------------------------------------------------------------
printf '+tree CsrUnit_tb_top.dut\nassert -module uvm_pkg\n' > coverage_exclude.cfg
rm -rf $VDB $SIMV $SIMV.daidir csrc coverage_report urgReport $LOGDIR $SUMMARY compile.log
mkdir -p $LOGDIR

vcs -sverilog -full64 -ntb_opts uvm-1.2 +incdir+. -timescale=1ns/1ps \
    -debug_access+all \
    -cm $CM_FLAGS \
    -cm_dir $VDB -cm_hier coverage_exclude.cfg \
    -o $SIMV \
    $SRC_FILES \
    +define+UVM_NO_DPI -l compile.log 2>&1

VCS_RC=$?
# VCS can return 0 even when it reports errors and builds no simv, so check
# the exit code, the log, AND that the executable exists.
if [ $VCS_RC -ne 0 ] || [ ! -x ./$SIMV ] || grep -qE "^Error-" compile.log; then
    echo "Compilation FAILED"
    grep -E -A4 "^Error-" compile.log
    exit 1
fi
echo "=== Compile OK ==="

# ------------------------------------------------------------
# 2. Run every test (own log + own coverage database name)
# ------------------------------------------------------------
declare -A RES PASSN FAILN UVMERR SVAERR
NPASS=0; NFAIL=0

for t in "${TESTS[@]}"; do
    log=$LOGDIR/$t.log
    printf "Running %-45s ... " "$t"

    ./$SIMV -cm $CM_FLAGS \
        -cm_dir $VDB -cm_hier coverage_exclude.cfg -cm_name "$t" \
        +UVM_TESTNAME=$t +UVM_VERBOSITY=UVM_LOW \
        +UVM_TIMEOUT=500000000,YES +ntb_random_seed=$SEED \
        -l $log > /dev/null 2>&1
    rc=$?

    # UVM report summary counters
    uerr=$(grep -E "^UVM_ERROR *:"  $log | tail -1 | awk '{print $NF}')
    ufat=$(grep -E "^UVM_FATAL *:"  $log | tail -1 | awk '{print $NF}')
    # plain SVA / simulator errors not routed through UVM
    sva=$(grep -cE "^Error:|[Aa]ssertion .* failed" $log)
    # Scoreboard report box (if it prints):  PASS : n    FAIL : n
    spass=$(sed -n 's/.*[[:space:]]PASS[[:space:]]*:[[:space:]]*\([0-9][0-9]*\).*/\1/p' $log | tail -1)
    sfail=$(sed -n 's/.*[[:space:]]FAIL[[:space:]]*:[[:space:]]*\([0-9][0-9]*\).*/\1/p' $log | tail -1)
    # If the scoreboard prints no PASS/FAIL counts, show "-" and rely on the
    # UVM error/fatal counts instead of failing the test for a missing line.
    uerr=${uerr:-NA}; ufat=${ufat:-NA}
    spass=${spass:--}; sfail=${sfail:--}

    status=PASS
    grep -q "UVM Report Summary" $log   || status="FAIL(no-summary/crash)"
    [ "$uerr"  != "0" ]                 && status="FAIL"
    [ "$ufat"  != "0" ]                 && status="FAIL"
    [ "$sfail" != "0" ] && [ "$sfail" != "-" ] && status="FAIL"
    [ "$sva"   != "0" ]                 && status="FAIL"
    [ "$spass" = "0" ]                  && status="FAIL(no-txns)"
    [ $rc -ne 0 ]                       && status="FAIL(rc=$rc)"

    RES[$t]=$status; PASSN[$t]=$spass; FAILN[$t]=$sfail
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
echo "============================================================================================"
echo " TEST RESULTS  (seed=$SEED)"
echo "============================================================================================"
printf "%-46s %-10s %8s %8s %9s %8s\n" "TEST" "STATUS" "SB_PASS" "SB_FAIL" "UVM_E/F" "SVA_ERR"
echo "--------------------------------------------------------------------------------------------"
for t in "${TESTS[@]}"; do
    printf "%-46s %-10s %8s %8s %9s %8s\n" "$t" "${RES[$t]}" "${PASSN[$t]}" "${FAILN[$t]}" "${UVMERR[$t]}" "${SVAERR[$t]}"
done
echo "--------------------------------------------------------------------------------------------"
echo " TOTAL: ${#TESTS[@]}   PASSED: $NPASS   FAILED: $NFAIL"
if [ $NFAIL -ne 0 ]; then
    echo ""
    echo " FAILED TESTS (see $LOGDIR/<test>.log):"
    for t in "${TESTS[@]}"; do
        [ "${RES[$t]}" != "PASS" ] && echo "   - $t : ${RES[$t]}"
    done
fi
echo "============================================================================================"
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
    grep -E "SCORE|cg_|Group|GROUP|^ *[0-9.]+ +[0-9]+ +[0-9]+" coverage_report/groups.txt | head -50
else
    echo "WARNING: coverage_report/groups.txt was not generated -> no covergroup data in the database."
    echo "  Check: (1) logs/urg.log for errors,"
    echo "         (2) CsrUnit_env.sv connects the monitors to the coverage subscriber,"
    echo "         (3) try removing '-cm_hier coverage_exclude.cfg' from the compile and simv lines."
fi

echo ""
echo "Full HTML report : coverage_report/dashboard.html"
echo "Covergroup detail: coverage_report/groups.txt"
echo "Per-test logs    : $LOGDIR/    Summary: $SUMMARY"

[ $NFAIL -eq 0 ] && exit 0 || exit 1
