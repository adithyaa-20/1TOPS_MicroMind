class c_24_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_24_5;
    c_24_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0xx011xxz1xx011z1x1x0z10x1zz1xzxxzzxxzzzxxxzxzxxzxxzzzxxxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
