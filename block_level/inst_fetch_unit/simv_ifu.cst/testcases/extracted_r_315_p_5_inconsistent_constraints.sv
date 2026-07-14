class c_315_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_315_5;
    c_315_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzz1zzz11x1111xx1zzx101zzxz10zxzxzzxzxzxzzzxxzzxxxzzxxxxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
