class c_353_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_353_5;
    c_353_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xz0010zzzzx10z11x101xz1zx00z10xzxzzzzxzxzxxzxxzzxzxzxzxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
