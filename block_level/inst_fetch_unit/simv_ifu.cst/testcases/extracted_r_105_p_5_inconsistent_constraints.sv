class c_105_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_105_5;
    c_105_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz100x0zz1zzz11xx111z11x1100zz1zxzzxxzzzzzxxxzzxxxxxxxzxzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
