class c_227_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_227_5;
    c_227_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zxx100z01z00z0x0zx10xzxx1xx0xzzxzzzxzzxzxzzzzzxxzzzxzzzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
