class c_175_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_175_5;
    c_175_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z01zz11x01z1x00zz1xx0x1zz1001z1zzzxzzxxxxzxzzzzxzxxxzzzzzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
