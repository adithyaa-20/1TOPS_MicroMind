//------------------------------------------------------------------------
// PrefetchBuffer_vseq_corner.sv
// TC27-TC34 (Corner) and TC35-TC37 (Error / Illegal) virtual sequences.
//------------------------------------------------------------------------

class TC27_Corner_AllZeros_Data_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC27_Corner_AllZeros_Data_vseq)
    function new(string name = "TC27_Corner_AllZeros_Data_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        fork
            do_write(4, 1, 2'd1, 32'h0, 32'h0, 32'h0);
            do_decode_idle(4);
        join
        parallel_write_read(0, 4);
    endtask
endclass


class TC28_Corner_AllOnes_Data_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC28_Corner_AllOnes_Data_vseq)
    function new(string name = "TC28_Corner_AllOnes_Data_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        fork
            do_write(4, 1, 2'd2, 32'hFFFF_FFFF, 32'hFFFF_FFFF, 32'h0);
            do_decode_idle(4);
        join
        parallel_write_read(0, 4);
    endtask
endclass


class TC29_Corner_SingleEntryFIFO_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC29_Corner_SingleEntryFIFO_vseq)
    function new(string name = "TC29_Corner_SingleEntryFIFO_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(1, 0);
        parallel_write_read(1, 1);   // simultaneous write+read at count==1
    endtask
endclass


class TC30_Corner_FlushDuringWrite_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC30_Corner_FlushDuringWrite_vseq)
    function new(string name = "TC30_Corner_FlushDuringWrite_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        // flush_buffer and fetch_valid asserted the same cycle - flush must win
        fork
            do_write(1);
            do_flush(1);
        join
    endtask
endclass


class TC31_Corner_FlushDuringRead_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC31_Corner_FlushDuringRead_vseq)
    function new(string name = "TC31_Corner_FlushDuringRead_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(2, 0);
        // flush_buffer and read_enable asserted the same cycle - flush must win
        fork
            do_read(1);
            do_flush(1);
        join
    endtask
endclass


class TC32_Corner_RapidResetFlushAlt_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC32_Corner_RapidResetFlushAlt_vseq)
    function new(string name = "TC32_Corner_RapidResetFlushAlt_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        repeat (5) begin
            do_reset(2);
            fork
                do_write(1);
                do_decode_idle(1);
            join
            do_flush(2);
            fork
                do_write(1);
                do_decode_idle(1);
            join
        end
    endtask
endclass


class TC33_Corner_FullSimRW_Loop_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC33_Corner_FullSimRW_Loop_vseq)
    function new(string name = "TC33_Corner_FullSimRW_Loop_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(4, 0);    // fill to 4
        parallel_write_read(16, 16);  // 16 cycles of simultaneous RW at full
    endtask
endclass


class TC34_Corner_CountNeverExceedsFour_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC34_Corner_CountNeverExceedsFour_vseq)
    function new(string name = "TC34_Corner_CountNeverExceedsFour_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_crand(5000, 60, 60);
    endtask
endclass


class TC35_Illegal_WriteWhenFull_Sustained_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC35_Illegal_WriteWhenFull_Sustained_vseq)
    function new(string name = "TC35_Illegal_WriteWhenFull_Sustained_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(4, 0);    // fill to 4
        fork
            do_write(20);              // fetch_valid held for 20 cycles while full
            do_decode_idle(20);
        join
    endtask
endclass


class TC36_Illegal_ReadWhenEmpty_Sustained_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC36_Illegal_ReadWhenEmpty_Sustained_vseq)
    function new(string name = "TC36_Illegal_ReadWhenEmpty_Sustained_vseq"); super.new(name); endfunction
    task body();
        do_reset(5);                   // guaranteed empty
        fork
            do_read(20);                // read_enable held for 20 cycles while empty
            do_fetch_idle(20);
        join
    endtask
endclass


class TC37_Illegal_FlushAndReset_Same_Cycle_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC37_Illegal_FlushAndReset_Same_Cycle_vseq)
    function new(string name = "TC37_Illegal_FlushAndReset_Same_Cycle_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(3, 0);
        // rst_n=0 and flush_buffer=1 asserted the same cycle - async reset must win
        fork
            do_reset(1);
            do_flush(1);
        join
    endtask
endclass
