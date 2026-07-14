class c_442_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_442_5;
    c_442_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz0001zzx0x11z10zzxx01xz1z0z10zzxxzzxzxxzzxxxzxzzzxxxzzzxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
