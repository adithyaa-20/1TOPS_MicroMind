class c_80_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_80_5;
    c_80_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzx0xx1zx11xxz1x101xz0x1xxz1xz0zxxxzzxzzxzxxxxxzxzxxxxxzzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
