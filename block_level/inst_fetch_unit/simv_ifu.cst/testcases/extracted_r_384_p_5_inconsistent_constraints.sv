class c_384_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_384_5;
    c_384_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1110z11100xz0111zxzz0xxz1z10x0x1zzzzzxzxxxxxzxzxxzzzzzzxzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
