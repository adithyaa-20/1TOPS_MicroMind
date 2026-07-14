class c_323_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_323_5;
    c_323_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z110xx00zxxzz1x10zzz00zz1x001x1xxxxzxxxxzzzxzxxxzzzxzzxxxxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
