class c_251_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_251_5;
    c_251_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z10011z1z11zx1xx1z1x1z0xz01x001xzzxzzzxzzzxxzxzxzxxzxxzzzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
