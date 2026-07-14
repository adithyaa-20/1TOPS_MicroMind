class c_381_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_381_5;
    c_381_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz0z110z0xz1101xxx0zx1zz01x0xx0xzxxxxzxxzzzzxzzxxzzxzzxzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
