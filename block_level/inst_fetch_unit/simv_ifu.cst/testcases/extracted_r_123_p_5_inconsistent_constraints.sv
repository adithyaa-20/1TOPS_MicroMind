class c_123_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_123_5;
    c_123_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z1xzxx010000xxxzzz1x0011z0x0zzxzzzxxzzxxzxzzxzxzxzzxxzzxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
