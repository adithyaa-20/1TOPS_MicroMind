class c_161_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_161_5;
    c_161_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0101x0xxxzx0010xz0zx11zx0zx1001xzxxxzzzxzxzxxzzxzxxzxzzzxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
