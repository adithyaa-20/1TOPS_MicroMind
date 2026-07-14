#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

TEST="boot_rom_full_test"
SIM="vcs"
SEED="random"
VERBOSITY="UVM_MEDIUM"
WAVES=0
GUI=0
ADDR_WIDTH=10
DECODE_CHECK=0
CLEAN=0

usage() {
    echo "Usage: ./run.sh [TEST] [-sim vcs|questa|xcelium] [-seed N|random]"
    echo "                [-verbosity UVM_LEVEL] [-waves] [-gui]"
    echo "                [-addr_width N] [-decode_check 0|1] [-clean]"
    exit 0
}

if [[ $# -gt 0 && "$1" != -* ]]; then
    TEST="$1"
    shift
fi

while [[ $# -gt 0 ]]; do
    case "$1" in
        -sim)          SIM="$2"; shift 2 ;;
        -seed)         SEED="$2"; shift 2 ;;
        -verbosity)    VERBOSITY="$2"; shift 2 ;;
        -waves)        WAVES=1; shift ;;
        -gui)          GUI=1; shift ;;
        -addr_width)   ADDR_WIDTH="$2"; shift 2 ;;
        -decode_check) DECODE_CHECK="$2"; shift 2 ;;
        -clean)        CLEAN=1; shift ;;
        -h|--help)     usage ;;
        *) echo "Unknown option: $1" >&2; exit 1 ;;
    esac
done

RUN_DIR="run_${TEST}_$$"
LOG_COMPILE="compile.log"
LOG_RUN="${TEST}.log"

if [[ $CLEAN -eq 1 ]]; then
    rm -rf csrc simv simv.daidir vc_hdrs.h *.vcd *.log ucli.key DVEfiles \
           work transcript vsim.wlf qrun.out xcelium.d xrun.log xrun.history \
           run_boot_rom_* simv.vdb coverage_report 2>/dev/null || true
    echo "Cleaned build/run artifacts."
    exit 0
fi

if [[ ! -f bootloader.hex ]]; then
    echo "ERROR: bootloader.hex not found in $SCRIPT_DIR" >&2
    exit 1
fi

if [[ ! -f filelist.f ]]; then
    echo "ERROR: filelist.f not found in $SCRIPT_DIR" >&2
    exit 1
fi

echo "=============================================================="
echo " Simulator   : $SIM"
echo " Test        : $TEST"
echo " Seed        : $SEED"
echo " Verbosity   : $VERBOSITY"
echo " ADDR_WIDTH  : $ADDR_WIDTH"
echo " DECODE_CHECK: $DECODE_CHECK"
echo " Waves       : $WAVES"
echo "=============================================================="

case "$SIM" in
    vcs)
        SEED_ARG=""
        [[ "$SEED" != "random" ]] && SEED_ARG="+ntb_random_seed=${SEED}"

        # NOTE: -cm must be passed to BOTH the compile (vcs) and run (simv)
        # steps, with matching metric lists, or the corresponding coverage
        # types (line/cond/tgl/branch/fsm/assert) will silently be absent
        # from the merged simv.vdb and drop out of the urg report.
        # "group" is NOT a valid -cm metric name in this VCS version
        # (legal flags: line cond fsm tgl obc path assert branch sdc
        # property_path) — functional/covergroup ("GROUP") coverage is
        # collected automatically whenever any -cm mode is enabled, so it
        # does not need (and must not have) its own flag here.
        vcs -full64 -sverilog -ntb_opts uvm-1.2 -timescale=1ns/1ps \
            -f filelist.f \
            -pvalue+boot_tb_top.ADDR_WIDTH="${ADDR_WIDTH}" \
            -pvalue+boot_tb_top.ADDR_DECODE_CHECK="${DECODE_CHECK}" \
            -cm line+cond+tgl+branch+fsm+assert \
            -cm_dir simv.vdb \
            -l "${LOG_COMPILE}" \
            -o simv

        ./simv +UVM_TESTNAME="${TEST}" +UVM_VERBOSITY="${VERBOSITY}" \
            ${SEED_ARG} \
            -cm line+cond+tgl+branch+fsm+assert \
            -cm_dir simv.vdb \
            -cm_name "${TEST}" \
            $([[ $WAVES -eq 1 ]] && echo "+DUMP_WAVES") \
            -l "${LOG_RUN}"
        ;;

    questa)
        SEED_ARG=""
        [[ "$SEED" != "random" ]] && SEED_ARG="-sv_seed ${SEED}"

        vlib work 2>/dev/null || true
        vlog -sv -timescale 1ns/1ps -mfcu -f filelist.f \
            -l "${LOG_COMPILE}"

        VSIM_MODE="-c"
        [[ $GUI -eq 1 ]] && VSIM_MODE=""

        vsim ${VSIM_MODE} -uvm -voptargs=+acc work.boot_tb_top \
            -generic /boot_tb_top/ADDR_WIDTH="${ADDR_WIDTH}" \
            -generic /boot_tb_top/ADDR_DECODE_CHECK="${DECODE_CHECK}" \
            +UVM_TESTNAME="${TEST}" +UVM_VERBOSITY="${VERBOSITY}" \
            ${SEED_ARG} \
            $([[ $WAVES -eq 1 ]] && echo "+DUMP_WAVES") \
            -do "run -all; quit -f" \
            -l "${LOG_RUN}"
        ;;

    xcelium)
        SEED_ARG=""
        [[ "$SEED" != "random" ]] && SEED_ARG="-svseed ${SEED}"

        GUI_ARG="-R"
        [[ $GUI -eq 1 ]] && GUI_ARG="-gui -R"

        xrun -uvm -access +rwc -sv -timescale 1ns/1ps \
            -f filelist.f \
            -defparam boot_tb_top.ADDR_WIDTH="${ADDR_WIDTH}" \
            -defparam boot_tb_top.ADDR_DECODE_CHECK="${DECODE_CHECK}" \
            ${GUI_ARG} \
            +UVM_TESTNAME="${TEST}" +UVM_VERBOSITY="${VERBOSITY}" \
            ${SEED_ARG} \
            $([[ $WAVES -eq 1 ]] && echo "+DUMP_WAVES") \
            -l "${LOG_RUN}"
        ;;

    *)
        echo "Unknown -sim '$SIM'. Use vcs, questa, or xcelium." >&2
        exit 1
        ;;
esac

echo "=============================================================="
if grep -qE "UVM_ERROR *:.*[1-9]|UVM_FATAL *:.*[1-9]" "${LOG_RUN}" 2>/dev/null; then
    echo " RESULT: FAIL - see ${LOG_RUN}"
    exit 1
else
    echo " RESULT: PASS (no UVM_ERROR/UVM_FATAL) - see ${LOG_RUN}"
fi
echo "=============================================================="
