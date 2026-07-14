class c_254_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_254_5;
    c_254_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1011100zxx1z000xx0zxz01zz010x1xzzxxzzzzzxxzzxzzxzxxxxxxxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
