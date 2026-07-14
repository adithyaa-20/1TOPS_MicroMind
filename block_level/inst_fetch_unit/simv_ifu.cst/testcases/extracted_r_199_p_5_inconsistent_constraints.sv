class c_199_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_199_5;
    c_199_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1xz1x10xx100x10x1x00z000zx01z1xzzzxzxxzxxzzzzzxxzxxxzzzzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
