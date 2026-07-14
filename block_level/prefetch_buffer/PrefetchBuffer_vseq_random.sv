//------------------------------------------------------------------------
// PrefetchBuffer_vseq_random.sv
// TC18-TC19 (Random) and TC20-TC26 (Constrained Random) virtual sequences.
//------------------------------------------------------------------------

class TC18_Random_Unconstrained_1K_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC18_Random_Unconstrained_1K_vseq)
    function new(string name = "TC18_Random_Unconstrained_1K_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_random(1000);
    endtask
endclass


class TC19_Random_Unconstrained_10K_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC19_Random_Unconstrained_10K_vseq)
    function new(string name = "TC19_Random_Unconstrained_10K_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_random(10000);
    endtask
endclass


class TC20_CRand_BurstWrite_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC20_CRand_BurstWrite_vseq)
    function new(string name = "TC20_CRand_BurstWrite_vseq"); super.new(name); endfunction
    task body();
        int unsigned burst_len;
        do_reset(3);
        burst_len = $urandom_range(4, 8);
        fork
            do_write(burst_len);
            do_decode_idle(burst_len);
        join
    endtask
endclass


class TC21_CRand_BurstRead_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC21_CRand_BurstRead_vseq)
    function new(string name = "TC21_CRand_BurstRead_vseq"); super.new(name); endfunction
    task body();
        int unsigned burst_len;
        do_reset(3);
        parallel_write_read(4, 0);   // pre-fill to 4
        burst_len = $urandom_range(4, 8);
        fork
            do_read(burst_len);
            do_fetch_idle(burst_len);
        join
    endtask
endclass


class TC22_CRand_SteadyState_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC22_CRand_SteadyState_vseq)
    function new(string name = "TC22_CRand_SteadyState_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(2, 0);   // seed occupancy to 2 (avoids 0/4 boundary)
        // Balanced write/read probability keeps occupancy oscillating in [1,3]
        parallel_crand(500, 50, 50);
    endtask
endclass


class TC23_CRand_RandomFlush_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC23_CRand_RandomFlush_vseq)
    function new(string name = "TC23_CRand_RandomFlush_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        random_flush_traffic(200, 5, 70, 70);
    endtask
endclass


class TC24_CRand_BackpressureWrite_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC24_CRand_BackpressureWrite_vseq)
    function new(string name = "TC24_CRand_BackpressureWrite_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        // fetch_valid=1 continuously, read_enable=0 until full ...
        fork
            do_write(6);       // 4 succeed, remaining held off by Buffer_full
            do_decode_idle(6);
        join
        // ... then read_enable=1 until empty
        fork
            do_read(6);
            do_fetch_idle(6);
        join
    endtask
endclass


class TC25_CRand_BackpressureRead_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC25_CRand_BackpressureRead_vseq)
    function new(string name = "TC25_CRand_BackpressureRead_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(4, 0);   // pre-fill so a drain-to-empty can be observed
        // read_enable=1 continuously, fetch_valid=0 until empty detected ...
        fork
            do_read(6);
            do_fetch_idle(6);
        join
        // ... then fetch_valid=1 (fill back up)
        fork
            do_write(6);
            do_decode_idle(6);
        join
    endtask
endclass


class TC26_CRand_InstrPatterns_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC26_CRand_InstrPatterns_vseq)
    function new(string name = "TC26_CRand_InstrPatterns_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        // 8 writes: 2x all_zero, 2x all_ones, 2x alternating, 2x fully random
        fork
            begin
                do_write(2, 1, 2'd1); // all_zero
                do_write(2, 1, 2'd2); // all_ones
                do_write(2, 1, 2'd3); // alternating
                do_write(2, 0, 2'd0); // random
            end
            do_decode_idle(8);
        join
        parallel_write_read(0, 8);
    endtask
endclass
