#!/usr/bin/env bash
#=====================================================================
# run.sh -- build + run the ExecuteStage block-level UVM testbench.
#
# Usage:
#   ./run.sh <test_name> [extra +plusargs...]     # run one test
#   ./run.sh regress                              # full Section 5 regression
#   ./run.sh sanity                                # just the pre-submit gate (5.1)
#   ./run.sh cov_report                            # merge + report coverage
#
# Environment overrides:
#   SIMULATOR   = vcs (default) | questa | xrun
#   SEED        = random seed (default: random per invocation)
#   VERBOSITY   = UVM_LOW (default) | UVM_MEDIUM | UVM_HIGH | UVM_FULL
#   WAVES       = 0 (default) | 1   -- dumps ExecuteStage_tb_top.vcd
#
# Regression turnaround targets (Test Plan Section 8):
#   full regression < 2 hours, sanity < 2 minutes.
#=====================================================================
set -euo pipefail

SIMULATOR="${SIMULATOR:-vcs}"
VERBOSITY="${VERBOSITY:-UVM_LOW}"
WAVES="${WAVES:-0}"
FILELIST="Ex_stage_filelist.f"
WORK_DIR="work"
LOG_DIR="logs"

mkdir -p "$WORK_DIR" "$LOG_DIR"

# All Section 5 test classes, one +UVM_TESTNAME per Test Plan TC ID.
# TC-CR-01..03 and TC-RND-01 default to shorter loop counts for CI;
# override via +num_txns=/+num_cycles=/+num_ops= for full-length runs.
#
# FIX: this array previously only listed 6 of the ~32 test classes
# defined in ExecuteStage_test.sv, so `./run.sh regress` silently
# skipped every directed/corner/error/stress test not in that short
# list (TC-DIR-02..09, all TC-COR-*, all TC-ERR-*, TC-STR-01/04, the
# *_v2 AXI-background variants, etc). Coverage was stuck at ~45%
# because ~26 already-written, already-wired-up tests simply never
# ran. Expanded to the full set below so `regress` actually exercises
# every TC-ID in the test plan.
ALL_TESTS=(
    ex_test_sanity                          # TC-SAN-01
    ex_test_dir_alu_all_ops                 # TC-DIR-01
    ex_test_dir_branch_all_conditions       # TC-DIR-02
    ex_test_dir_fwd_toggle                  # TC-DIR-03
    ex_test_dir_load_all_widths             # TC-DIR-04
    ex_test_dir_store_all_widths            # TC-DIR-05
    ex_test_dir_jalr                        # TC-DIR-06
    ex_test_dir_muldiv                      # TC-DIR-07
    ex_test_dir_result_mux                  # TC-DIR-08
    ex_test_dir_pc_src_priority             # TC-DIR-09
    ex_test_rnd_fully_random                # TC-RND-01
    ex_test_rnd_fully_random_v2             # TC-RND-01 (zero-wait variant)
    ex_test_rnd_axi_timing                  # TC-RND-02
    ex_test_cr_legal_opcode                 # TC-CR-01
    ex_test_cr_muldiv_load_overlap          # TC-CR-02
    ex_test_cr_operand_boundary             # TC-CR-03
    ex_test_cor_alu_extremes                # TC-COR-01
    ex_test_cor_pc_wrap                     # TC-COR-02
    ex_test_cor_jalr_alignments             # TC-COR-03
    ex_test_cor_load_store_boundary         # TC-COR-04
    ex_test_cor_load_store_boundary_v2      # TC-COR-07
    ex_test_cor_muldiv_special              # TC-COR-05
    ex_test_cor_fw_axi_overlap              # TC-COR-06
    ex_test_err_illegal_alu_ctrl            # TC-ERR-01
    ex_test_err_illegal_result_src          # TC-ERR-02
    ex_test_err_axi_error                   # TC-ERR-03
    ex_test_err_axi_protocol_violation      # TC-ERR-04
    ex_test_dir_load_all_widths_v2          # TC-DIR-10
    ex_test_dir_store_all_widths_v2         # TC-DIR-11
    ex_test_str_alu_no_bubbles              # TC-STR-01
    ex_test_str_loads_max_rate              # TC-STR-02
    ex_test_str_muldiv_saturation           # TC-STR-03
    ex_test_str_muldiv_loads_combo          # TC-STR-04
    ex_test_dir_branch_closure              # TC-DIR-12: branch coverage closure (SYSTEM fn3 sweep, full shamt sweep, AXI fault x width cross, muldiv special ops)
)

compile_vcs() {
    vcs -full64 -sverilog -ntb_opts uvm-1.2 \
        -timescale=1ns/1ps \
        -debug_access+all \
        -cm line+cond+branch+tgl+assert+fsm -cm_dir "$WORK_DIR/cm.vdb" \
        -l "$LOG_DIR/compile.log" \
        -f "$FILELIST" \
        -o "$WORK_DIR/simv"
}

run_vcs() {
    local test_name="$1"; shift
    local seed="${SEED:-$RANDOM}"
    local waves_arg=""
    [[ "$WAVES" == "1" ]] && waves_arg="+dump"
    # FIX: -cm_name was previously missing here. Without it, VCS buckets
    # every run's coverage data under the same default test-name slot
    # inside cm.vdb, so each successive ./run.sh <test> invocation
    # overwrites the previous run's coverage instead of accumulating
    # alongside it -- `urg -dir work/cm.vdb` then only ever reports the
    # single most-recently-run test ("Total tests in report: 1"), no
    # matter how many distinct tests were actually run. Tagging each
    # run with its own -cm_name "$test_name" gives every test a
    # distinct entry in the shared cm.vdb (same -cm_dir across all
    # runs, so URG still merges them into one report) so a
    # multi-test/regression coverage report reflects all tests run.
    "$WORK_DIR/simv" -cm line+cond+branch+tgl+assert -cm_dir "$WORK_DIR/cm.vdb" \
        -cm_name "$test_name" \
        +UVM_TESTNAME="$test_name" \
        +UVM_VERBOSITY="$VERBOSITY" \
        +uvm_set_action=\*,*,UVM_ERROR,UVM_DISPLAY\|UVM_COUNT\|UVM_STOP \
        +uvm_max_quit_count=1 \
        -sv_seed "$seed" \
        $waves_arg "$@" \
        -l "$LOG_DIR/${test_name}.log"
}
compile_questa() {
    vlib "$WORK_DIR/work" 2>/dev/null || true
    vlog -sv -mfcu -f "$FILELIST" -l "$LOG_DIR/compile.log" -work "$WORK_DIR/work"
}

run_questa() {
    local test_name="$1"; shift
    local seed="${SEED:-$RANDOM}"
    vsim -c -work "$WORK_DIR/work" ExecuteStage_tb_top \
        +UVM_TESTNAME="$test_name" +UVM_VERBOSITY="$VERBOSITY" \
        -sv_seed "$seed" -do "coverage save -onexit ${test_name}.ucdb; run -all; quit" \
        -l "$LOG_DIR/${test_name}.log" "$@"
}

compile_xrun() {
    xrun -uvm -sv -f "$FILELIST" -elaborate -l "$LOG_DIR/compile.log" \
        -covdut ExecuteStage -coverage all -covoverwrite -covtest "\$UVM_TESTNAME"
}

run_xrun() {
    local test_name="$1"; shift
    local seed="${SEED:-$RANDOM}"
    xrun -R -uvm +UVM_TESTNAME="$test_name" +UVM_VERBOSITY="$VERBOSITY" \
        -svseed "$seed" -covtest "$test_name" -l "$LOG_DIR/${test_name}.log" "$@"
}

compile_all() {
    case "$SIMULATOR" in
        vcs)    compile_vcs ;;
        questa) compile_questa ;;
        xrun)   compile_xrun ;;
        *) echo "Unknown SIMULATOR=$SIMULATOR (expected vcs|questa|xrun)"; exit 1 ;;
    esac
}

run_one() {
    local test_name="$1"; shift
    echo "==> Running $test_name ($SIMULATOR)"
    case "$SIMULATOR" in
        vcs)    run_vcs    "$test_name" "$@" ;;
        questa) run_questa "$test_name" "$@" ;;
        xrun)   run_xrun   "$test_name" "$@" ;;
    esac
    if grep -qE "UVM_FATAL *: *[1-9]|UVM_ERROR *: *[1-9]|\*\* Error|TEST FAILED" "$LOG_DIR/${test_name}.log"; then
        echo "    FAIL: $test_name (see $LOG_DIR/${test_name}.log)"
        return 1
    else
        echo "    PASS: $test_name"
        return 0
    fi
}

cov_report() {
    case "$SIMULATOR" in
        vcs)
            # -format text: emit plain-text reports (dashboard.txt etc.)
            # instead of the HTML dashboard, so the summary can be
            # grepped/cat'd directly from the terminal or CI logs.
            urg -dir "$WORK_DIR/cm.vdb" -report "$WORK_DIR/urgReport" -format text
            echo "Coverage report: $WORK_DIR/urgReport/dashboard.txt"
            ;;
        questa)
            vcover merge "$WORK_DIR/merged.ucdb" *.ucdb
            vcover report -html "$WORK_DIR/merged.ucdb"
            ;;
        xrun)
            imc -load "$WORK_DIR/cov_work" -exec "report -detail -summary" \
                > "$LOG_DIR/coverage_summary.txt"
            ;;
    esac
}

main() {
    local cmd="${1:-}"; shift || true

    case "$cmd" in
        "" )
            echo "Usage: $0 <test_name|regress|sanity|cov_report> [plusargs...]"
            exit 1
            ;;
        regress)
            compile_all
            fail_count=0
            for t in "${ALL_TESTS[@]}"; do
                run_one "$t" "$@" || fail_count=$((fail_count+1))
            done
            cov_report
            echo "==================================================="
            echo "Regression complete: $((${#ALL_TESTS[@]} - fail_count))/${#ALL_TESTS[@]} passed"
            echo "==================================================="
            [[ $fail_count -eq 0 ]]
            ;;
        sanity)
            compile_all
            run_one ex_test_sanity "$@"
            ;;
        cov_report)
            cov_report
            ;;
        *)
            compile_all
            run_one "$cmd" "$@"
            ;;
    esac
}

main "$@"
