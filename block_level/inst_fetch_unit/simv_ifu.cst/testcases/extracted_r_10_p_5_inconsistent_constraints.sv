class c_10_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_10_5;
    c_10_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x00zxx11xxz11xxz0x1xzxxxxx0z00xzxzzxxzzxxzxzxxxxzxxzxxxxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
