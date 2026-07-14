class c_197_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_197_5;
    c_197_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z00zx10x0xxxzzz00z01zz1x1xzxx0xzzzxzzzzxxzzxxzxxzzxxxzxzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
