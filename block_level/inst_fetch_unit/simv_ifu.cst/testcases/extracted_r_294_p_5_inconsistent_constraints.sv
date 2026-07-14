class c_294_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_294_5;
    c_294_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxz1z011001xx0z0xzz1zzxzx01z10zzxzxzzzzzxxzzxzxzzxxzxzzzxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
