class c_183_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_183_5;
    c_183_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx10xxzx1zx0zzzz11z10xzx0z0zx11xxzzzxzzxxzxzzzzzzzxzxzzxzzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
