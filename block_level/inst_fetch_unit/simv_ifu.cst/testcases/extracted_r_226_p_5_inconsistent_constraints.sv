class c_226_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_226_5;
    c_226_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zzzzx0zzx01zxzzxzz0x10z10x111xzzzxxxzzxzzzzzzzxxzzxzxzxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
