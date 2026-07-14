class c_205_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_205_5;
    c_205_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11xx11zzxx0111xz0z10x00xx1xz0z1xxxxzxzxxxzxxzzzzxzxxzxzzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
