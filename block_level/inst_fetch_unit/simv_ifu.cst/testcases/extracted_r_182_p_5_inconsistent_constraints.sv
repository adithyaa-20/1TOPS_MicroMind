class c_182_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_182_5;
    c_182_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0xxz01xx0xzxz0x0z1x0zx0x1x0zxxzzzzxzzzxxzxxxzxxzzxzzxzzxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
