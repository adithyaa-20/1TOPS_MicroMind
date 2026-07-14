class c_423_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_423_5;
    c_423_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz011xxz11zx011000110x11xzz1xz1zzxxzxzxzzxxzxzzxzxzzxzzzzxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
