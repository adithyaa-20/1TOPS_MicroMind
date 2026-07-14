class c_328_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_328_5;
    c_328_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z011xxz10xzzzxz1x1xxxzz11zz1zzzxzzzzxzxxxzxxzzxzzxzxzxzxxxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
