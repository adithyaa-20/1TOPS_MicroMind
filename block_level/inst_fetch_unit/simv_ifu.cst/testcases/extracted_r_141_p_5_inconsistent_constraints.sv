class c_141_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_141_5;
    c_141_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0xz00xx10z10zxx1xx0z0zz1xxz111xxxzxxxxxzzzxzxzzxzzzxxxzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
