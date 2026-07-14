class c_52_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_52_5;
    c_52_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1100100z0xx0x1zz0001x11xx1zx0xxzzxzxxzxzxzxxxxxzzzxzzzzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
