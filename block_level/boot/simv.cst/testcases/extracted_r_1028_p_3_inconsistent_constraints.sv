class c_1028_3;
    bit[31:0] stall_cycles = 32'h32;
    rand bit[31:0] rready_delay; // rand_mode = ON 

    constraint rready_delay_c_this    // (constraint_mode = ON) (boot_sequenceitem.sv:29)
    {
       (rready_delay inside {[0:5]});
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (boot_seq.sv:79)
    {
       (rready_delay == stall_cycles);
    }
endclass

program p_1028_3;
    c_1028_3 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0z00x00z1111z001x001z0z11z11z1xzzxxxxxzzzzxxzxzxzzzxzxzxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
