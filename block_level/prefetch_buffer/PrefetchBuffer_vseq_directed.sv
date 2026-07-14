//------------------------------------------------------------------------
// PrefetchBuffer_vseq_directed.sv
// TC01 (Sanity) and TC02-TC17 (Directed) virtual sequences.
//------------------------------------------------------------------------

class TC01_Sanity_Reset_EmptyCheck_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC01_Sanity_Reset_EmptyCheck_vseq)
    function new(string name = "TC01_Sanity_Reset_EmptyCheck_vseq"); super.new(name); endfunction
    task body();
        do_reset(5);
        parallel_write_read(0, 0); // observe idle/empty state for a few cycles
    endtask
endclass


class TC02_Directed_SingleWrite_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC02_Directed_SingleWrite_vseq)
    function new(string name = "TC02_Directed_SingleWrite_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        fork
            do_write(1, 0, 0, 32'hDEAD_BEEF, 32'h0000_1000, 32'h0);
            do_decode_idle(1);
        join
    endtask
endclass


class TC03_Directed_SingleRead_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC03_Directed_SingleRead_vseq)
    function new(string name = "TC03_Directed_SingleRead_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(1, 0);   // prime with 1 entry
        parallel_write_read(0, 1);   // read it back
    endtask
endclass


class TC04_Directed_PC_Pairing_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC04_Directed_PC_Pairing_vseq)
    function new(string name = "TC04_Directed_PC_Pairing_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        fork
            do_write(4, 0, 0, 32'h1111_0000, 32'h0000_0100, 32'h0000_0004);
            do_decode_idle(4);
        join
        parallel_write_read(0, 4);
    endtask
endclass


class TC05_Directed_FillToFull_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC05_Directed_FillToFull_vseq)
    function new(string name = "TC05_Directed_FillToFull_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        // 4 writes fill the FIFO; the 5th is issued while full and ignored by the DUT.
        fork
            do_write(5);
            do_decode_idle(5);
        join
    endtask
endclass


class TC06_Directed_DrainToEmpty_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC06_Directed_DrainToEmpty_vseq)
    function new(string name = "TC06_Directed_DrainToEmpty_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(4, 0);
        // 4 reads drain the FIFO; the 5th is issued while empty and ignored.
        fork
            do_read(5);
            do_fetch_idle(5);
        join
    endtask
endclass


class TC07_Directed_SimultaneousRW_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC07_Directed_SimultaneousRW_vseq)
    function new(string name = "TC07_Directed_SimultaneousRW_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(2, 0);   // fill to 2
        parallel_write_read(4, 4);   // 4 cycles of simultaneous write+read
    endtask
endclass


class TC08_Directed_WrPtrWrap_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC08_Directed_WrPtrWrap_vseq)
    function new(string name = "TC08_Directed_WrPtrWrap_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        fork
            do_write(4, 0, 0, 32'hA000_0000, 32'h0000_2000, 32'h4);
            do_decode_idle(4);
        join
        parallel_write_read(0, 4);   // drain, wr_ptr wraps 3->0
        fork
            do_write(4, 0, 0, 32'hB000_0000, 32'h0000_3000, 32'h4);
            do_decode_idle(4);
        join
        parallel_write_read(0, 4);
    endtask
endclass


class TC09_Directed_RdPtrWrap_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC09_Directed_RdPtrWrap_vseq)
    function new(string name = "TC09_Directed_RdPtrWrap_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(4, 0);
        parallel_write_read(0, 4);   // rd_ptr wraps 3->0
        parallel_write_read(4, 0);
        parallel_write_read(0, 4);
    endtask
endclass


class TC10_Directed_FlushWhileFull_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC10_Directed_FlushWhileFull_vseq)
    function new(string name = "TC10_Directed_FlushWhileFull_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(4, 0);
        do_flush(1);
    endtask
endclass


class TC11_Directed_FlushWhilePartial_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC11_Directed_FlushWhilePartial_vseq)
    function new(string name = "TC11_Directed_FlushWhilePartial_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(2, 0);
        do_flush(1);
        parallel_write_read(0, 1);   // subsequent read should give zeroed outputs
    endtask
endclass


class TC12_Directed_FlushThenWrite_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC12_Directed_FlushThenWrite_vseq)
    function new(string name = "TC12_Directed_FlushThenWrite_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        do_flush(1);
        parallel_write_read(4, 0);
        parallel_write_read(0, 4);
    endtask
endclass


class TC13_Directed_ResetMidRun_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC13_Directed_ResetMidRun_vseq)
    function new(string name = "TC13_Directed_ResetMidRun_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(3, 0);
        do_reset(1);   // async reset pulse mid-run, overrides in-progress state
    endtask
endclass


class TC14_Directed_OutputHold_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC14_Directed_OutputHold_vseq)
    function new(string name = "TC14_Directed_OutputHold_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(1, 0);
        parallel_write_read(0, 1);
        // 5 idle cycles observing output hold
        fork
            do_fetch_idle(5);
            do_decode_idle(5);
        join
    endtask
endclass


class TC15_Directed_WriteBlockedByFull_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC15_Directed_WriteBlockedByFull_vseq)
    function new(string name = "TC15_Directed_WriteBlockedByFull_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(4, 0);
        fork
            do_write(3);
            do_decode_idle(3);
        join
    endtask
endclass


class TC16_Directed_ReadBlockedByEmpty_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC16_Directed_ReadBlockedByEmpty_vseq)
    function new(string name = "TC16_Directed_ReadBlockedByEmpty_vseq"); super.new(name); endfunction
    task body();
        do_reset(5);   // FIFO guaranteed empty
        fork
            do_read(3);
            do_fetch_idle(3);
        join
    endtask
endclass


class TC17_Directed_FIFO_Order_AllPatterns_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC17_Directed_FIFO_Order_AllPatterns_vseq)
    function new(string name = "TC17_Directed_FIFO_Order_AllPatterns_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        // Walking-one PC values, checkerboard instruction pattern (alternating 0xAAAA_AAAA/0x5555_5555)
        fork
            do_write(4, 1, 2'd3, 32'h0000_0000, 32'h0000_0001, 32'h0000_0002);
            do_decode_idle(4);
        join
        parallel_write_read(0, 4);
    endtask
endclass
