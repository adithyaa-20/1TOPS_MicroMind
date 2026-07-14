class c_2487_5;
    rand bit[31:0] bready_delay; // rand_mode = ON 

    constraint bready_delay_c_this    // (constraint_mode = ON) (boot_sequenceitem.sv:76)
    {
       (bready_delay inside {[0:5]});
    }
    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (boot_seq.sv:444)
    {
       (bready_delay == 10);
    }
endclass

program p_2487_5;
    c_2487_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11zzzzz0xz0zxx1xxz1zz11zzxx1001zzzzzzzzzxxzzzxxzxzxxxxxzzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
