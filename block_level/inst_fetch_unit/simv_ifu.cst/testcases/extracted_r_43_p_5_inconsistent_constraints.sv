class c_43_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_43_5;
    c_43_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx1z00z1x0z111xxz01100x000xxx00zzxxxzzxzxzzzxxxxxzzzzxzzzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
