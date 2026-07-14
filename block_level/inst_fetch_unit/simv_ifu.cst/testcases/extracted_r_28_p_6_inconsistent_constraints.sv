class c_28_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_28_6;
    c_28_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x111zz1z1xx000z1000010xxzz0xx1z0zzxzxxxzxzzxzxzxzxzxxzxzxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
