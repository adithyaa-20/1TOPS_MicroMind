class c_396_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_396_5;
    c_396_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100zzz1z0xx1xx00zz0010zzzx0xzzxzxxxzxzxzxxxxxxxzzzzxzzzzzxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
