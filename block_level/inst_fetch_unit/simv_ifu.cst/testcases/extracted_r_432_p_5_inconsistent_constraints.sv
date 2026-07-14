class c_432_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_432_5;
    c_432_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zz0xxzzzz0x10zzz100z1x0x11011zxzzxzxxxxzxxzxzxxzzzzzzzxxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
