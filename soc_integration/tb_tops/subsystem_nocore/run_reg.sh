#!/bin/bash
# usage: ./run_reg.sh <simv> <outdir> "<seeds>"
cd /home/tops/1TOPS_MicroMind/soc_integration/tb_tops/subsystem_nocore || exit 1
SIMV=${1:-simv_all}; OUT=${2:-reg_$(date +%m%d_%H%M)}; SEEDS=${3:-"1 2 3"}
ulimit -f 4000000                         # safety: no single file above ~4 GB
mkdir -p $OUT; rm -rf $OUT/cov.vdb
SUM=$OUT/summary.txt
echo "commit $(git rev-parse --short HEAD)  $(date)  simv=$SIMV seeds=$SEEDS" > $SUM
echo "uncommitted RTL files: $(git status --porcelain -- ../../rtl | grep -vc '^??')" >> $SUM
[ -n "$(find ../../rtl -name '*.sv' -newer $SIMV | head -1)" ] && echo "WARNING: $SIMV is older than the RTL, rebuild" | tee -a $SUM
FRC=""; for i in 2 3 4 5 6 7 8 9; do FRC="$FRC +IRQ_FORCE_$i=SubsystemHdlTop.dut.i_periph.intr_src[$i]"; done
ISO="+ISO_I2C_ADDR=30003000 +ISO_I2C_MASK=0000FFFF +ISO_TIMER_ADDR=30004008 +ISO_TIMER_MASK=FFFFFFFF"
CM="-cm line+cond+fsm+tgl+branch+assert -cm_dir $OUT/cov.vdb"
TESTS=(
 "SubsystemSmokeTest:"
 "SubsystemRegisterAccessTest:"
 "SubsystemFieldSweepTest:"
 "SubsystemUseCaseTest:+STROBE_KNOWN"
 "SubsystemMemDecodeTest:"
 "SubsystemBridgeTest:"
 "BridgeBackpressureTest:"
 "SubsystemRandomDelayTest:"
 "SubsystemConcurrentCheckTest:"
 "SubsystemIrqNativeTest:"
 "SubsystemInterruptTest:+UART_IRQ_ID=1 $FRC"
 "SubsystemMultiInterruptTest:+UART_IRQ_ID=1 $FRC"
 "SubsystemPeripheralIsolationTest:$ISO"
 "SubsystemStressTest:"
 "SubsystemUartPinTest:+PIN_HOOKS"
 "SubsystemUartIsrTest:+PIN_HOOKS"
 "SubsystemGpioPinTest:+PIN_HOOKS"
 "SubsystemSpiPinTest:+PIN_HOOKS"
 "SubsystemI2cPinTest:+PIN_HOOKS"
)
printf '%-34s %-5s %s\n' TEST SEED RESULT | tee -a $SUM
for e in "${TESTS[@]}"; do
  T=${e%%:*}; A=${e#*:}
  for s in $SEEDS; do
    L=$OUT/${T}_$s.log
    ./runq.sh $SIMV $T $s $L $A $CM -cm_name ${T}_$s
    ue=$(grep -a '^UVM_ERROR :' $L | awk '{print $NF}')
    uf=$(grep -a '^UVM_FATAL :' $L | awk '{print $NF}')
    tp=$(grep -a 'TP_SUM\] .*FAIL' $L | head -1 | sed -E 's/.* ([0-9]+) FAIL.*/\1/')
    sk=$(grep -a 'TP_SUM\] .*SKIPPED' $L | head -1 | sed -E 's/.* ([0-9]+) SKIPPED.*/\1/')
    hw=$(grep -a 'HWSUM\] checks' $L | head -1 | sed -E 's/.*fails=([0-9]+).*/\1/')
    if [ -z "$ue" ]; then R="NO-SUMMARY"
    elif [ "$ue" != 0 ] || [ "${uf:-0}" != 0 ] || [ "${tp:-0}" != 0 ] || [ "${hw:-0}" != 0 ]; then
      R="FAIL err=$ue fatal=${uf:-0} tp_fail=${tp:-0} hw_fail=${hw:-0}"
    else R="PASS"; [ "${sk:-0}" != 0 ] && R="PASS-WITH-SKIPS skipped=$sk"; fi
    printf '%-34s %-5s %s\n' $T $s "$R" | tee -a $SUM
    case "$R" in PASS) rm -f $L;; esac
  done
done
echo "TOTAL: PASS=$(grep -c ' PASS$' $SUM) SKIPS=$(grep -c 'PASS-WITH-SKIPS' $SUM) FAIL=$(grep -cE ' (FAIL|NO-SUMMARY)' $SUM)" | tee -a $SUM
urg -dir $OUT/cov.vdb -hier cov_hier.cfg -format both -report $OUT/urg > $OUT/urg.log 2>&1
sed -n '1,30p' $OUT/urg/dashboard.txt | tee -a $SUM
