#!/bin/bash
# ── Step 1: Compile ──────────────────────────────────────────
vcs -sverilog -full64 -ntb_opts uvm-1.2 \
    +incdir+../common_riscv.sv \
    +incdir+../header_files \
    +incdir+. \
    ../common_riscv.sv/riscv_pkg.sv \
    DataBus_AXI4Lite.v \
    DataBus_AXI4Lite_assertion.sv \
    DataBus_AXI4Lite_tb_top.sv \
    -debug_access+all \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_hier coverage_exclude.cfg \
    +define+UVM_NO_DPI \
    -o simv_databus \
    -l compile.log

if [ $? -ne 0 ]; then
    echo "ERROR: Compilation failed — check compile.log"
    exit 1
fi
echo "============================================"
echo "=== Compile OK ==="
echo "============================================"

# ── Step 2: Simulate — main regression ───────────────────────
./simv_databus \
    -no_save \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_name databus_regression_v1 \
    +UVM_TESTNAME=databus_regression_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=500000000,YES \
    -l sim.log

if [ $? -ne 0 ]; then
    echo "ERROR: Simulation failed — check sim.log"
    exit 1
fi
echo "============================================"
echo "=== Simulation OK ==="
echo "============================================"

# ── Step 2a: Directed load/store + corner + misalignment tests ──
for T in sanity_test word_load_test byte_load_test half_load_test \
         byte_store_test half_store_test word_store_test \
         misaligned_half_load_test misaligned_word_store_test \
         misaligned_half_store_test \
         simultaneous_rw_test half_addr_boundary_test \
         word_addr_offsets_test back_to_back_ls_test \
         corner_addr_load_test corner_addr_store_test
do
    ./simv_databus -no_save -cm line+cond+fsm+tgl+branch+assert \
        -cm_name ${T}_v1 +UVM_TESTNAME=${T} \
        +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_${T}.log
    if [ $? -ne 0 ]; then echo "ERROR: ${T} failed"; exit 1; fi
done

# ── Step 2b: AXI error / handshake-order tests ───────────────
for T in read_error_test write_error_test \
         aw_before_w_test w_before_aw_test aw_w_same_cycle_test 
do
    ./simv_databus -no_save -cm line+cond+fsm+tgl+branch+assert \
        -cm_name ${T}_v1 +UVM_TESTNAME=${T} \
        +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_${T}.log
    if [ $? -ne 0 ]; then echo "ERROR: ${T} failed"; exit 1; fi
done

# ── Step 2c: Exokay directed test ────────────────────────────
./simv_databus \
    -no_save \
    -cm line+cond+fsm+tgl+branch+assert \
    -cm_name exokay_resp_v1 \
    +UVM_TESTNAME=exokay_resp_test \
    +UVM_VERBOSITY=UVM_LOW \
    +UVM_TIMEOUT=500000000,YES \
    -l sim_exokay.log
if [ $? -ne 0 ]; then
    echo "ERROR: exokay_resp_test failed — check sim_exokay.log"
    exit 1
fi

# ── Step 2d: Ready-delay directed test ───────────────────────
./simv_databus -no_save -cm line+cond+fsm+tgl+branch+assert \
    -cm_name ready_delay_v1 +UVM_TESTNAME=ready_delay_test \
    +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_ready_delay.log
if [ $? -ne 0 ]; then echo "ERROR: ready_delay_test failed"; exit 1; fi

# ── Step 2e: FSM reset-transition directed test ──────────────
./simv_databus -no_save -cm line+cond+fsm+tgl+branch+assert \
    -cm_name fsm_reset_read_v1 +UVM_TESTNAME=fsm_reset_read_test \
    +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_fsm_reset_read.log
if [ $? -ne 0 ]; then echo "ERROR: fsm_reset_read_test failed"; exit 1; fi

./simv_databus -no_save -cm line+cond+fsm+tgl+branch+assert \
    -cm_name fsm_reset_write_v1 +UVM_TESTNAME=fsm_reset_write_test \
    +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_fsm_reset_write.log
if [ $? -ne 0 ]; then echo "ERROR: fsm_reset_write_test failed"; exit 1; fi

# ── Step 2e2: Illegal-state force/recovery test (BRANCH closure) ────
./simv_databus -no_save -cm line+cond+fsm+tgl+branch+assert \
    -cm_name illegal_state_recovery_v1 +UVM_TESTNAME=illegal_state_recovery_test \
    +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_illegal_state_recovery.log
if [ $? -ne 0 ]; then echo "ERROR: illegal_state_recovery_test failed"; exit 1; fi

# ── Step 2f: Hang/watchdog tests (expected to end via watchdog, not exit-code gated) ──
for T in ar_never_acked_test w_never_acked_test
do
    ./simv_databus -no_save -cm line+cond+fsm+tgl+branch+assert \
        -cm_name ${T}_v1 +UVM_TESTNAME=${T} \
        +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_${T}.log
    # no exit-on-error here: these sequences intentionally never complete
    # the handshake and rely on the watchdog/UVM_TIMEOUT to end the test
done

# ── Step 2g: Random / constrained-random / stress tests ──────
for T in random_test constrained_random_test stress_test
do
    ./simv_databus -no_save -cm line+cond+fsm+tgl+branch+assert \
        -cm_name ${T}_v1 +UVM_TESTNAME=${T} \
        +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_${T}.log
    if [ $? -ne 0 ]; then echo "ERROR: ${T} failed"; exit 1; fi
done

# ── Step 2h: Added functionality tests ───────────────────────
for T in op_pair_matrix_test reserved_funct3_test addr_walking_test \
         store_data_pattern_test error_all_sizes_test latency_extremes_test \
         load_extract_matrix_test idle_quiet_test error_stress_test \
         reset_read_data_test reset_write_resp_test reset_fault_test \
         databus_extended_test
do
    ./simv_databus -no_save -cm line+cond+fsm+tgl+branch+assert \
        -cm_name ${T}_v1 +UVM_TESTNAME=${T} \
        +UVM_VERBOSITY=UVM_LOW +UVM_TIMEOUT=500000000,YES -l sim_${T}.log
    if [ $? -ne 0 ]; then echo "ERROR: ${T} failed"; exit 1; fi
    grep -E "UVM_ERROR :|UVM_FATAL :" sim_${T}.log
done

# ── Step 3: Coverage Report ───────────────────────────────────
urg -dir simv_databus.vdb \
    -hier Coverage_exclude.cfg \
    -report coverage_report \
    -format text

echo "============================================"
echo "Final Coverage Dashboard:"
echo "============================================"
cat coverage_report/dashboard.txt
