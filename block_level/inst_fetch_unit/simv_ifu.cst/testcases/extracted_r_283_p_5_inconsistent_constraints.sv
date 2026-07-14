class c_283_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_283_5;
    c_283_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00xz01000zzxx00z0xzz11zx11zz1z1zzzxxxzxzxzxzzxxzzxxzxzzxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
