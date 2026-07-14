class c_20_8;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:49)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_20_8;
    c_20_8 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0xzxz101x1x11z1x1xx0011xz11xxzxxzxxzxzzxxxzxzzxzxxzzxzzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
