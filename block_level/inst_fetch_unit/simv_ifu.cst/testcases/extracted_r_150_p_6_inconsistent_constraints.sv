class c_150_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_150_6;
    c_150_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0xzx1x100x1xzxz0zz1xx0zx011xxzzzxxzxzzxxzzzxzzxzxxzxxzxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
