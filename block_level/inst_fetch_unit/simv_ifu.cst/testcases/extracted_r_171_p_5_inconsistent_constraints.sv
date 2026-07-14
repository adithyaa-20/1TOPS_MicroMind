class c_171_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_171_5;
    c_171_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz11xxz0xxx1xz0z001x0x100010zx1xzxxzzzzzxzxzzzxzxxxzxzzzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
