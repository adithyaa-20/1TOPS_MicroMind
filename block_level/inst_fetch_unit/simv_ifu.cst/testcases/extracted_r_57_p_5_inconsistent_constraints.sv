class c_57_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_57_5;
    c_57_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1010101xxz10zx0z0zz0001z1x10z1xzxxxzxxzzzxxxzzzzzxxxxzxzzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
