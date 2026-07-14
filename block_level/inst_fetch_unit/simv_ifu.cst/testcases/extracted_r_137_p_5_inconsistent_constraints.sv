class c_137_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_137_5;
    c_137_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00xz0xx1xz01x1xzxz1x11x00011z1zzxxxxxzxzzxzxxxxzzxzxxxxzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
