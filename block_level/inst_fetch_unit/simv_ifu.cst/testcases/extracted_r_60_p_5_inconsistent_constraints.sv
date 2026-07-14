class c_60_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_60_5;
    c_60_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz0x00x1z11x10z0zzz10zx11x1z01zzxxzxxzxzzzxxxzzzxxxzxzxzxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
