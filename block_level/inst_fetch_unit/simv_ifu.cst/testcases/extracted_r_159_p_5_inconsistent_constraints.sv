class c_159_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_159_5;
    c_159_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zz010zx1001zz0z0z10zxz0zx1011zxzxzxzzzxzxzzxzzzzxzxxzxxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
