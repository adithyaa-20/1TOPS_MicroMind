class c_247_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_247_5;
    c_247_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzx1z0zz0x1z0zzx10xz1x1zx111zx0zzxxxzxxzzxxzzxzzzzxzxxzxxxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
