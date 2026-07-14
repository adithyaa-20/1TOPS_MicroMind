class c_1044_5;
    bit[31:0] hold_cycles = 32'ha;
    rand bit[31:0] bready_delay; // rand_mode = ON 

    constraint bready_delay_c_this    // (constraint_mode = ON) (boot_sequenceitem.sv:90)
    {
       (bready_delay inside {[0:5]});
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (boot_seq.sv:214)
    {
       (bready_delay == hold_cycles);
    }
endclass

program p_1044_5;
    c_1044_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1100000zz1zzxz0000zz1xxxx10zzxzzzzxzzxxxzzzzxxzxxzxxzzzxxxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
