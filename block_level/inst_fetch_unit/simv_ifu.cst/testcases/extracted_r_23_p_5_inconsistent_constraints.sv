class c_23_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_23_5;
    c_23_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zz10zz0xz1z0zzzx10x1x10zzz000zzzxxzzxzzzxxzzxzzxzxzzzxxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
