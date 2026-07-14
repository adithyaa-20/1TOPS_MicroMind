class c_34_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_34_5;
    c_34_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz111x1x01zxz1x000z0x01000x00xxxxzzzzzxxxzzzzzxxxzxxxzxxzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
