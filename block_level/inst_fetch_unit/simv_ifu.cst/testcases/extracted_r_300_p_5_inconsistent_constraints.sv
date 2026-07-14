class c_300_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_300_5;
    c_300_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z0zx1x0z111z11x10z10110000z1zzxzzxxzxzxxxxxzzzxzzzxzzzzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
