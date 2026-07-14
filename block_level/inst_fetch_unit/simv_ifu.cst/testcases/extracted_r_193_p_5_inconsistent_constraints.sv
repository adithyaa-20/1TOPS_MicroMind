class c_193_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_193_5;
    c_193_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz110zz0z1zz010x11zz11x1z011zx0xxzxzxzzzzzzxzzxxxxxzxzxxxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
