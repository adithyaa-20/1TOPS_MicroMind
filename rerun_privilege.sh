#!/usr/bin/env bash
set -o pipefail
DEVICE="${1:-privilege}"
ROOT="$HOME/1TOPS_MicroMind"
SANITY="$ROOT/Sanity_tb"
ARCH_DIR="$ROOT/riscv-arch-test"
TARGETDIR="$ROOT/riscv-isa-sim/arch_test_target"

INC_DIRS=(
  stage_level/fetch_stage stage_level/decode_stage stage_level/execute_stage
  block_level/header_files block_level/pipe_reg_if_id block_level/pipe_reg_id_ie
  block_level/csr_unit block_level/trap_handler block_level/inst_decoder
  block_level/control_unit block_level/reg_file block_level/extend_unit
  block_level/hazard-unit block_level/pc block_level/inst_fetch_unit
  block_level/prefetch_buffer block_level/pc_src_ctrl_unit block_level/alu_unit
  block_level/data_bus block_level/lsb_clear block_level/result_mux
  block_level/mul_div_unit
)
INCS=("+incdir+.")
for d in "${INC_DIRS[@]}"; do INCS+=("+incdir+$ROOT/$d"); done

cd "$SANITY" || exit 1
rm -rf simv_arch_test simv_arch_test.daidir csrc ucli.key vc_hdrs.h
rm -f compile_arch_test.log

echo "=== [1/2] VCS compile ==="
if ! vcs -full64 -sverilog -timescale=1ns/1ps -debug_access+all \
      -o simv_arch_test "${INCS[@]}" \
      core_memory_pkg.sv imem_model.sv dmem_model.sv \
      PcSrcCtrlUnit.v DataBus_AXI4Lite.v MulDivUnit.v ResultMux.v \
      "$ROOT/block_level/alu_unit/AluUnit.v" \
      "$ROOT/block_level/lsb_clear/LsbClear.v" \
      RiscvTop.sv arch_test_tb.sv -l compile_arch_test.log; then
  echo "!!! VCS compile FAILED. First errors:"
  grep -n -m 10 -E "^Error|Error-\[" compile_arch_test.log
  exit 1
fi
[ -x simv_arch_test ] || { echo "!!! simv_arch_test not produced"; exit 1; }
echo "compile OK"

echo "=== [2/2] riscv-arch-test: $DEVICE ==="
cd "$ARCH_DIR" || exit 1
rm -rf "work/rv32i_m/$DEVICE"
make RISCV_TARGET=riscvtop TARGETDIR="$TARGETDIR" XLEN=32 RISCV_DEVICE="$DEVICE" \
  2>&1 | tee "$SANITY/${DEVICE}_run.log"
exit ${PIPESTATUS[0]}
