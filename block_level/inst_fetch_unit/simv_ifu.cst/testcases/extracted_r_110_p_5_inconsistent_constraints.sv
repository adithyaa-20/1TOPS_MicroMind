class c_110_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_110_5;
    c_110_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z0xz1111001x101xx00zxxz11z000zzzxxzxzxzxxzxxxzzxxzzxxzxzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
