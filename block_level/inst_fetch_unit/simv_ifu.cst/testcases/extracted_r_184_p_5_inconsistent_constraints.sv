class c_184_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_184_5;
    c_184_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxxxxz0z101xx1z0xxx10zx01z11zz0zzxzzxzzzzzxzzzzxzxxxzxzzzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
