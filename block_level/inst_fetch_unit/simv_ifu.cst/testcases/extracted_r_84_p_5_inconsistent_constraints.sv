class c_84_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_84_5;
    c_84_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx11110xxz1z1x00z100x0xzx11zx01xxxzxzzzzxzxxzzxxzxzzzzxxzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
