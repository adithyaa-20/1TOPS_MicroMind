class c_230_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_230_6;
    c_230_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111zx01z0xxz0100zz0xz0x01zz01111zzxzxzxzzxzxxxzzzzxxxzxxzxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
