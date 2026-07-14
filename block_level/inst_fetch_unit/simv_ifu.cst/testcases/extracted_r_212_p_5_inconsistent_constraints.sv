class c_212_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_212_5;
    c_212_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz1xzzzz111xzzz0x1x0xxx0111xx10xxzxzzzzzzzxxxxxzxzxzxzxxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
