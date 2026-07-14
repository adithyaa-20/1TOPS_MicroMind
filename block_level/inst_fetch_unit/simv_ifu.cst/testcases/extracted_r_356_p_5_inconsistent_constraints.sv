class c_356_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_356_5;
    c_356_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011z0z100zz0xx0zzxz01z1010z10100xxzzzxzzxxxxzxzxxxxzzxzzzxxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
