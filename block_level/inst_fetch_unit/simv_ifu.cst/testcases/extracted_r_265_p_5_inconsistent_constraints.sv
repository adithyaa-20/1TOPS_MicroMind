class c_265_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_265_5;
    c_265_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00100100111xxzx10xzxxzx1x1z01011zxzxxxzxxxzzxzxzzxxzzxxxzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
