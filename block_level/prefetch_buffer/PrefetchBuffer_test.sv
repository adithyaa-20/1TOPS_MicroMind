//------------------------------------------------------------------------
// PrefetchBuffer_test.sv
// Top-level UVM test. All test classes extend PrefetchBuffer_base_test.
// Each concrete test class starts its matching TCxx virtual sequence on
// the environment's virtual sequencer. Select a test with:
//   +UVM_TESTNAME=test_TC02_Directed_SingleWrite
//------------------------------------------------------------------------
class PrefetchBuffer_base_test extends uvm_test;

    `uvm_component_utils(PrefetchBuffer_base_test)

    PrefetchBuffer_env    env;
    virtual PrefetchBuffer_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = PrefetchBuffer_env::type_id::create("env", this);
        if (!uvm_config_db#(virtual PrefetchBuffer_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "virtual interface not set for test")
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction

    // Override in each concrete test to return the virtual sequence to run.
    virtual function PrefetchBuffer_base_vseq get_vseq();
        `uvm_fatal("NOVSEQ", "get_vseq() not overridden by concrete test")
        return null;
    endfunction

    task run_phase(uvm_phase phase);
        PrefetchBuffer_base_vseq vseq;
        phase.raise_objection(this);
        vif.rst_n        = 1'b0;
        vif.flush_buffer = 1'b0;
        vseq = get_vseq();
        vseq.start(env.vseqr);
        repeat (5) @(posedge vif.clk);
        phase.drop_objection(this);
    endtask

endclass : PrefetchBuffer_base_test


`define PB_TEST(TC_CLASS) \
    class test_``TC_CLASS extends PrefetchBuffer_base_test; \
        `uvm_component_utils(test_``TC_CLASS) \
        function new(string name = `"test_``TC_CLASS`", uvm_component parent = null); \
            super.new(name, parent); \
        endfunction \
        virtual function PrefetchBuffer_base_vseq get_vseq(); \
            TC_CLASS v = TC_CLASS::type_id::create("v"); \
            return v; \
        endfunction \
    endclass : test_``TC_CLASS

// Sanity
`PB_TEST(TC01_Sanity_Reset_EmptyCheck_vseq)

// Directed
`PB_TEST(TC02_Directed_SingleWrite_vseq)
`PB_TEST(TC03_Directed_SingleRead_vseq)
`PB_TEST(TC04_Directed_PC_Pairing_vseq)
`PB_TEST(TC05_Directed_FillToFull_vseq)
`PB_TEST(TC06_Directed_DrainToEmpty_vseq)
`PB_TEST(TC07_Directed_SimultaneousRW_vseq)
`PB_TEST(TC08_Directed_WrPtrWrap_vseq)
`PB_TEST(TC09_Directed_RdPtrWrap_vseq)
`PB_TEST(TC10_Directed_FlushWhileFull_vseq)
`PB_TEST(TC11_Directed_FlushWhilePartial_vseq)
`PB_TEST(TC12_Directed_FlushThenWrite_vseq)
`PB_TEST(TC13_Directed_ResetMidRun_vseq)
`PB_TEST(TC14_Directed_OutputHold_vseq)
`PB_TEST(TC15_Directed_WriteBlockedByFull_vseq)
`PB_TEST(TC16_Directed_ReadBlockedByEmpty_vseq)
`PB_TEST(TC17_Directed_FIFO_Order_AllPatterns_vseq)

// Random
`PB_TEST(TC18_Random_Unconstrained_1K_vseq)
`PB_TEST(TC19_Random_Unconstrained_10K_vseq)

// Constrained random
`PB_TEST(TC20_CRand_BurstWrite_vseq)
`PB_TEST(TC21_CRand_BurstRead_vseq)
`PB_TEST(TC22_CRand_SteadyState_vseq)
`PB_TEST(TC23_CRand_RandomFlush_vseq)
`PB_TEST(TC24_CRand_BackpressureWrite_vseq)
`PB_TEST(TC25_CRand_BackpressureRead_vseq)
`PB_TEST(TC26_CRand_InstrPatterns_vseq)

// Corner
`PB_TEST(TC27_Corner_AllZeros_Data_vseq)
`PB_TEST(TC28_Corner_AllOnes_Data_vseq)
`PB_TEST(TC29_Corner_SingleEntryFIFO_vseq)
`PB_TEST(TC30_Corner_FlushDuringWrite_vseq)
`PB_TEST(TC31_Corner_FlushDuringRead_vseq)
`PB_TEST(TC32_Corner_RapidResetFlushAlt_vseq)
`PB_TEST(TC33_Corner_FullSimRW_Loop_vseq)
`PB_TEST(TC34_Corner_CountNeverExceedsFour_vseq)

// Illegal / Error
`PB_TEST(TC35_Illegal_WriteWhenFull_Sustained_vseq)
`PB_TEST(TC36_Illegal_ReadWhenEmpty_Sustained_vseq)
`PB_TEST(TC37_Illegal_FlushAndReset_Same_Cycle_vseq)

// Stress
`PB_TEST(TC38_Stress_MaxThroughput_vseq)
`PB_TEST(TC39_Stress_AlternateFillDrain_vseq)
`PB_TEST(TC40_Stress_RandomFlush_HighRate_vseq)
`PB_TEST(TC41_Stress_MaxDuration_Random_vseq)

`undef PB_TEST
