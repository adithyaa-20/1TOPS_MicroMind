class c_125_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_125_5;
    c_125_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx110z000z1z0zzzz101zz0zx0z00xxzxxzzzxzxzzzxxzzzxzxzzzzzxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
