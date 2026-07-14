class c_153_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_153_5;
    c_153_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxx0z11x110xzzx00000xxzz00000xxxzxxzzzxxzxxxxxxzzxzxxxzxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
