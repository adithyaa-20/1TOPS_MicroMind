class c_95_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_95_5;
    c_95_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z10x110x1x010zx1zx01z0x11zxxz0xzxxzxxxzzzzxzxzxxzxzzzxxzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
