class c_170_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_170_5;
    c_170_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0xxz0x1zxx0x11000x00111zx10xxxzzxzxzxxxzzxzzzzzzxxxxzxzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
