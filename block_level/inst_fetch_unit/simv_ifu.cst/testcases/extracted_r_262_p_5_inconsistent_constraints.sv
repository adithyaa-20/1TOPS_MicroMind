class c_262_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_262_5;
    c_262_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001xxxx1z0xxz11z10101z001z0x0z0xxxxzxzzzzzzxzxzzzzxxxxzxzxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
