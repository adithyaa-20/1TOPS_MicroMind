class c_428_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_428_5;
    c_428_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx000z01011zx11x001z1x01z11x00x0xzxxxxzzxzzzzzxxxxxzxxzzzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
