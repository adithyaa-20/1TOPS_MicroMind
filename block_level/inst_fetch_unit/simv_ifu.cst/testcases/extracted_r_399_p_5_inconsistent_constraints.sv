class c_399_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_399_5;
    c_399_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z1z1zxzzz0z10001zzx00zzx00x0zzzzzxxxxxxzzxzzzxxxzxxzzxxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
