#!/bin/bash
# Usage:
#   ./run.sh main   -> directed main program only
#   ./run.sh irq    -> interrupt scenario only
#   ./run.sh all    -> full sequence (both, default TB behavior)
#
# Requires core_sanity_tb.sv to check $test$plusargs("MAIN_ONLY") /
# $test$plusargs("IRQ_ONLY") around the two phases in the initial block
# (see note at bottom of this script).

set -e

TEST="${1:-all}"

VCS_SRC="core_memory_pkg.sv imem_model.sv dmem_model.sv \
    PcSrcCtrlUnit.v DataBus_AXI4Lite.v MulDivUnit.v ResultMux.v \
    /home/tops/1TOPS_MicroMind/block_level/alu_unit/AluUnit.v \
    /home/tops/1TOPS_MicroMind/block_level/lsb_clear/LsbClear.v \
    RiscvTop.sv core_sanity_tb.sv"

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

echo "=== Compiling ==="
vcs -full64 -sverilog -timescale=1ns/1ps -debug_access+all \
    $VCS_INCDIRS $VCS_SRC -l compile.log

case "$TEST" in
  main)
    echo "=== Running: directed main program only ==="
    ./simv +MAIN_ONLY -l sim_main.log
    ;;
  irq)
    echo "=== Running: interrupt scenario only ==="
    ./simv +IRQ_ONLY -l sim_irq.log
    ;;
  all)
    echo "=== Running: full sequence (main + irq) ==="
    ./simv -l sim_full.log
    ;;
  *)
    echo "Unknown test '$TEST'. Usage: ./run.sh {main|irq|all}"
    exit 1
    ;;
esac
