class c_56_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_56_5;
    c_56_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111xxz1x0z00x1x0z000zzzzx000x1x0zxzzzxxzzzxxzxzxxzxzzxzxzzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
