class c_387_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_387_5;
    c_387_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xxzz11010zzz1x11zz1x0xz001zzz1zzzxxzzxxzxxxzzxxxxxxxzxzzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
