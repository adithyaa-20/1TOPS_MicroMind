#!/bin/bash
#==========================================================================
# run.sh
# Compile + simulate if_stage (FetchStage)-level UVM testbench (VCS).
#
# Usage:
#   ./run.sh <test_name> [seed]     # single test (original behavior)
#   ./run.sh all [seed]             # full regression, one command,
#                                    # prints a PASS/FAIL summary at the end
#
# Example:
#   ./run.sh FetchStage_base_test
#   ./run.sh FetchStage_flush_test 12345
#   ./run.sh all
#   ./run.sh all 12345
#==========================================================================
set -e

SIMV=simv_if_stage
COV_DIR=coverage_report
URG_REPORT_DIR=urgReport
LOG_DIR=regression_logs

# Full test list -- keep this in sync with FetchStage_test.sv.
ALL_TESTS=(
    FetchStage_base_test
    FetchStage_redirect_test
    FetchStage_fetch_latency_test
    FetchStage_buffer_test
    FetchStage_flush_test
    FetchStage_stall_test
    FetchStage_fault_test
    FetchStage_stress_test
    FetchStage_reset_test
    FetchStage_illegal_state_test
    FetchStage_redirect_buf_full_test
    FetchStage_axi_protocol_viol_test
    FetchStage_freeze_test
)

MODE=${1:-FetchStage_base_test}
SEED=${2:-1}

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

PASS_TESTS=()
FAIL_TESTS=()

mkdir -p "${LOG_DIR}"

#---------------------------------------------------------------
# Compile once, shared by every test run below.
#---------------------------------------------------------------
compile() {
    echo "=== Compiling if_stage testbench (UVM) ==="
    vcs -full64 -sverilog -ntb_opts uvm-1.2 \
        -timescale=1ns/1ps \
        -debug_access+all \
        -kdb \
        -cm line+cond+fsm+branch+tgl \
        -cm_dir ${COV_DIR} \
        -cm_hier ./cov.cfg \
        -f If_stage_filelist.f \
        -l compile.log \
        -o ${SIMV}
}

#---------------------------------------------------------------
# Run one test, classify PASS/FAIL from the UVM report summary,
# and record it into PASS_TESTS / FAIL_TESTS.
#   $1 = test name
#   $2 = seed
#   $3 = log file path to write
#---------------------------------------------------------------
run_and_check() {
    local test=$1
    local seed=$2
    local log=$3

    echo ""
    echo ">>> Running ${test} (seed=${seed})"

    # Don't let a UVM_FATAL's non-zero exit code trip `set -e` and
    # abort the whole regression loop.
    ./${SIMV} \
        +UVM_TESTNAME=${test} \
        +ntb_random_seed=${seed} \
        -cm line+cond+fsm+branch+tgl \
        -cm_dir ${COV_DIR} \
        -cm_name ${test}_seed${seed} \
        -cm_hier ./cov.cfg \
        -l "${log}" || true

    local n_err n_fatal
    n_err=$(grep -E "UVM_ERROR[[:space:]]*:" "${log}"   | tail -1 | grep -oE "[0-9]+$")
    n_fatal=$(grep -E "UVM_FATAL[[:space:]]*:" "${log}" | tail -1 | grep -oE "[0-9]+$")

    if [ -z "${n_err}" ] || [ -z "${n_fatal}" ]; then
        echo -e "  ${RED}FAIL${NC} -- no UVM report summary found in ${log} (sim may have crashed/hung)"
        FAIL_TESTS+=("${test} (no summary -- check ${log})")
        return
    fi

    if [ "${n_err}" -eq 0 ] && [ "${n_fatal}" -eq 0 ]; then
        echo -e "  ${GREEN}PASS${NC} -- UVM_ERROR=${n_err} UVM_FATAL=${n_fatal}"
        PASS_TESTS+=("${test}")
    else
        echo -e "  ${RED}FAIL${NC} -- UVM_ERROR=${n_err} UVM_FATAL=${n_fatal}  (see ${log})"
        FAIL_TESTS+=("${test} (UVM_ERROR=${n_err} UVM_FATAL=${n_fatal})")
    fi
}

#---------------------------------------------------------------
# Print the final PASS/FAIL tally.
#---------------------------------------------------------------
print_summary() {
    local total=$(( ${#PASS_TESTS[@]} + ${#FAIL_TESTS[@]} ))
    echo ""
    echo "=================================================="
    echo "                REGRESSION SUMMARY"
    echo "=================================================="
    echo    "  Total : ${total}"
    echo -e "  ${GREEN}Passed: ${#PASS_TESTS[@]}${NC}"
    echo -e "  ${RED}Failed: ${#FAIL_TESTS[@]}${NC}"
    if [ ${#FAIL_TESTS[@]} -gt 0 ]; then
        echo ""
        echo "  Failed tests:"
        for t in "${FAIL_TESTS[@]}"; do
            echo -e "    ${RED}- ${t}${NC}"
        done
    fi
    echo "=================================================="
}

#---------------------------------------------------------------
# Main
#---------------------------------------------------------------
compile

if [ "${MODE}" == "all" ] || [ "${MODE}" == "regression" ]; then
    for t in "${ALL_TESTS[@]}"; do
        run_and_check "${t}" "${SEED}" "${LOG_DIR}/${t}_seed${SEED}.log"
    done
else
    # Single-test mode keeps writing to sim.log, same as before.
    run_and_check "${MODE}" "${SEED}" "sim.log"
fi

print_summary

echo ""
echo "  compile log : compile.log"
echo "  logs dir    : ${LOG_DIR}/  (per-test logs when run with 'all')"
echo "  waveform    : fetch_stage_tb_top.vcd"
echo "  coverage db : ${COV_DIR}"

# --- Locate the actual coverage database directory on disk ---
# VCS does NOT always append .vdb automatically to whatever is passed to
# -cm_dir; it depends on version/options. Check both possibilities so the
# urg step below doesn't silently point at a nonexistent path.
if [ -d "${COV_DIR}.vdb" ]; then
    CM_DB="${COV_DIR}.vdb"
elif [ -d "${COV_DIR}" ]; then
    CM_DB="${COV_DIR}"
else
    echo "ERROR: could not find coverage database (looked for ${COV_DIR}.vdb and ${COV_DIR})"
    exit 1
fi

echo ""
echo "=== Generating coverage dashboard (urg) ==="
urg -dir ${CM_DB} -report ${URG_REPORT_DIR} -format both

echo ""
echo "=== Coverage Dashboard ==="
if [ -f "${URG_REPORT_DIR}/dashboard.txt" ]; then
    cat ${URG_REPORT_DIR}/dashboard.txt
else
    echo "WARNING: ${URG_REPORT_DIR}/dashboard.txt not found. Check urg output above for errors."
fi

echo ""
echo "To view the full HTML report:"
echo "  ${URG_REPORT_DIR}/dashboard.html"

# Non-zero exit if anything failed -- useful if this is ever hooked into CI.
if [ ${#FAIL_TESTS[@]} -gt 0 ]; then
    exit 1
fi
