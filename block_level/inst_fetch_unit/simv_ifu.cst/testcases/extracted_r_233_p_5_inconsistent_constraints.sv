class c_233_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_233_5;
    c_233_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x01000z10xzz000x0xxz0zz0zx1x010zzzxzxxxzxxxxxxxxxzxxzxxxzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
