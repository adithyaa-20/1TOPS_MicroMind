//------------------------------------------------------------------------
// PrefetchBuffer_vseq_stress.sv
// TC38-TC41 Stress / Back-to-Back virtual sequences.
//------------------------------------------------------------------------

class TC38_Stress_MaxThroughput_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC38_Stress_MaxThroughput_vseq)
    function new(string name = "TC38_Stress_MaxThroughput_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_write_read(4, 0);   // fill so simultaneous RW has data flowing
        fork
            do_write(10000, 0, 0, 32'h0000_0001, 32'h0000_0000, 32'h0000_0004);
            do_read(10000);
        join
    endtask
endclass


class TC39_Stress_AlternateFillDrain_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC39_Stress_AlternateFillDrain_vseq)
    rand int unsigned num_iterations;
    function new(string name = "TC39_Stress_AlternateFillDrain_vseq");
        super.new(name);
        num_iterations = 500;
    endfunction
    task body();
        do_reset(3);
        repeat (num_iterations) begin
            fork
                do_write(4);
                do_decode_idle(4);
            join
            fork
                do_read(4);
                do_fetch_idle(4);
            join
        end
    endtask
endclass


class TC40_Stress_RandomFlush_HighRate_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC40_Stress_RandomFlush_HighRate_vseq)
    function new(string name = "TC40_Stress_RandomFlush_HighRate_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        random_flush_traffic(20000, 20, 70, 70);
    endtask
endclass


class TC41_Stress_MaxDuration_Random_vseq extends PrefetchBuffer_base_vseq;
    `uvm_object_utils(TC41_Stress_MaxDuration_Random_vseq)
    function new(string name = "TC41_Stress_MaxDuration_Random_vseq"); super.new(name); endfunction
    task body();
        do_reset(3);
        parallel_random(50000);   // no idle cycles - both agents fully random
    endtask
endclass
