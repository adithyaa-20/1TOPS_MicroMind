#!/bin/bash
# ── Step 1: Compile (once) ───────────────────────────────────
# Code + assertion coverage via -cm. Covergroups need no flag.
rm -rf simv_ext.vdb simv_ext.daidir csrc coverage_report logs
mkdir -p logs

vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv \
    +incdir+. \
    ../common_riscv.sv/riscv_pkg.sv \
    ControlUnit_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    +define+UVM_NO_DPI \
    -o simv_ext \
    -l compile.log || { echo "COMPILE FAILED - see compile.log"; exit 1; }
# ── Step 2: Simulate ALL tests ───────────────────────────────
TESTS="
cu_sanity_test
cu_directed_test
cu_random_test
cu_constrained_test
cu_corner_test
cu_error_test
cu_stress_test
cu_regression_test
cu_system_csr_reg_test
cu_system_csr_imm_test
cu_system_priv_test
cu_system_sweep_test
cu_decode_shadow_test
cu_bitflip_test
cu_rtype_exhaustive_test
cu_itype_exhaustive_test
cu_opc_fn3_exhaustive_test
cu_no_history_test
cu_weighted_all_test
cu_closure_test
cu_plan_exhaustive_test
cu_plan_transition_test
cu_plan_boundary_test
cu_plan_xprop_test
"

for t in $TESTS; do
    echo ">>> Running $t"
    ./simv_ext \
        -no_save \
        -cm line+cond+fsm+tgl+branch+assert \
        -cm_name $t \
        +UVM_TESTNAME=$t \
        +UVM_VERBOSITY=UVM_LOW \
        +UVM_TIMEOUT=500000000,YES \
        +MAX_CYCLES=5000000 \
        -l logs/sim_$t.log
done

# ── Step 3: Per-test PASS/FAIL summary ───────────────────────
# A test passes only if ALL of these hold:
#   - "TEST RESULT : PASSED" banner is present
#   - UVM_ERROR = 0 and UVM_FATAL = 0
#   - no SVA failure ("A-xx FAIL"); SVA uses $error, which the UVM
#     banner does not count, so the banner alone can lie
#   - scoreboard saw > 0 transactions (an empty run must not pass)
#   - no WATCHDOG fatal
echo "============================================"
echo "Test Results"
echo "============================================"
total=0; passed=0; failed_list=""
for t in $TESTS; do
    total=$((total+1))
    log=logs/sim_$t.log

    banner=$(grep -c "TEST RESULT : PASSED" "$log" 2>/dev/null); banner=${banner:-0}
    uerr=$(grep -E '^UVM_ERROR +:' "$log" 2>/dev/null | tail -1 | awk '{print $NF}'); uerr=${uerr:-NA}
    ufat=$(grep -E '^UVM_FATAL +:' "$log" 2>/dev/null | tail -1 | awk '{print $NF}'); ufat=${ufat:-NA}
    sva=$(grep -cE 'A-[0-9]{2} FAIL' "$log" 2>/dev/null); sva=${sva:-0}
    txn=$(grep -o 'Total Transactions : *[0-9]*' "$log" 2>/dev/null | tail -1 | grep -o '[0-9]*$'); txn=${txn:-0}
    wd=$(grep -c "WATCHDOG" "$log" 2>/dev/null); wd=${wd:-0}

    why=""
    [ -f "$log" ]        || why="$why no-log"
    [ "$banner" -ge 1 ]  || why="$why no-PASS-banner"
    [ "$uerr" = 0 ]      || why="$why UVM_ERROR=$uerr"
    [ "$ufat" = 0 ]      || why="$why UVM_FATAL=$ufat"
    [ "$sva" -eq 0 ]     || why="$why SVA_FAIL=$sva"
    [ "$txn" -gt 0 ]     || why="$why zero-transactions"
    [ "$wd" -eq 0 ]      || why="$why WATCHDOG"

    if [ -z "$why" ]; then
        printf "  PASS  %-30s (txns=%s)\n" "$t" "$txn"
        passed=$((passed+1))
    else
        printf "  FAIL  %-30s %s\n" "$t" "$why"
        failed_list="$failed_list $t"
    fi
done
echo "--------------------------------------------"
echo "  $passed / $total tests passed"
[ -n "$failed_list" ] && echo "  FAILED:$failed_list"
