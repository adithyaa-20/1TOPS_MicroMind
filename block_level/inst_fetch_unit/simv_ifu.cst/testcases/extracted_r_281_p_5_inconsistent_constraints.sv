class c_281_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_281_5;
    c_281_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01zx1xxz0zx01x01zz0x011z10x0000zxxzzxzzxzzzzzxxxxzxzzxzzxxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
