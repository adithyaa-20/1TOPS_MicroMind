class c_124_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_124_5;
    c_124_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01001zx1z11x0xxxz1011110xxzz1x0xzxxxzxzzxzzxxzzzzxxxzxxzzzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
