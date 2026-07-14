class c_314_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_314_5;
    c_314_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11zzz0xxx10zz11zz0x11z10xx00z1zzxxxxxzxzzzxzzxxxzxxzxzzxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
