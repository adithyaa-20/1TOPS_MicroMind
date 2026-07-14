#!/bin/bash
rm -rf simv_pb.vdb simv_pb simv_pb.daidir coverage_report urgReport csrc simv.daidir *.vdb

vcs -sverilog -full64 -ntb_opts uvm-1.2 +incdir+. \
    PrefetchBuffer.v PrefetchBuffer_if.sv PrefetchBuffer_assertion.sv \
    PrefetchBuffer_pkg.sv PrefetchBuffer_tb_top.sv \
    +define+UVM_NO_DPI -timescale=1ns/1ps -debug_access+all \
    -cm line+cond+tgl+branch+assert -cm_dir simv_pb.vdb -cm_hier coverage_exclude.cfg \
    -o simv_pb -l compile.log 2>&1

if [ $? -ne 0 ]; then
    echo "Compilation FAILED"
    grep "^Error" compile.log
    exit 1
fi
echo "=== Compile OK ==="

TESTS=(
    test_TC02_Directed_SingleWrite_vseq
    test_TC03_Directed_SingleRead_vseq
    test_TC05_Directed_FillToFull_vseq
    test_TC06_Directed_DrainToEmpty_vseq
    test_TC07_Directed_SimultaneousRW_vseq
    test_TC08_Directed_WrPtrWrap_vseq
    test_TC09_Directed_RdPtrWrap_vseq
    test_TC10_Directed_FlushWhileFull_vseq
    test_TC11_Directed_FlushWhilePartial_vseq
    test_TC12_Directed_FlushThenWrite_vseq
    test_TC15_Directed_WriteBlockedByFull_vseq
    test_TC16_Directed_ReadBlockedByEmpty_vseq
    test_TC17_Directed_FIFO_Order_AllPatterns_vseq
    test_TC27_Corner_AllZeros_Data_vseq
    test_TC28_Corner_AllOnes_Data_vseq
    test_TC33_Corner_FullSimRW_Loop_vseq
    test_TC04_Directed_PC_Pairing_vseq
    test_TC13_Directed_ResetMidRun_vseq
    test_TC14_Directed_OutputHold_vseq
    test_TC26_CRand_InstrPatterns_vseq
    test_TC30_Corner_FlushDuringWrite_vseq
    test_TC31_Corner_FlushDuringRead_vseq
    test_TC35_Illegal_WriteWhenFull_Sustained_vseq
    test_TC36_Illegal_ReadWhenEmpty_Sustained_vseq
    test_TC37_Illegal_FlushAndReset_Same_Cycle_vseq
    test_TC18_Random_Unconstrained_1K_vseq
    test_TC20_CRand_BurstWrite_vseq
    test_TC21_CRand_BurstRead_vseq
    test_TC38_Stress_MaxThroughput_vseq
    test_TC32_Corner_RapidResetFlushAlt_vseq
)

for T in "${TESTS[@]}"; do
    echo "=== Running $T ==="
    ./simv_pb -cm line+cond+tgl+branch+assert -cm_dir simv_pb.vdb -cm_hier coverage_exclude.cfg \
        -cm_name $T +UVM_TESTNAME=$T +UVM_VERBOSITY=UVM_LOW \
        +UVM_TIMEOUT=500000000,YES "$@" -l sim_${T}.log 2>&1
    if [ $? -ne 0 ]; then
        echo "Simulation FAILED for $T"
        exit 1
    fi
done

echo "=== All Simulations OK ==="
urg -dir simv_pb.vdb -report coverage_report -format both 2>&1
echo "============================================"
echo "Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
