class c_450_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_450_5;
    c_450_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zxx0zzzzz01zx01z0z00000zx1z1xxxzzxxxxxzxxxzxxzxzzxxzxzzxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
