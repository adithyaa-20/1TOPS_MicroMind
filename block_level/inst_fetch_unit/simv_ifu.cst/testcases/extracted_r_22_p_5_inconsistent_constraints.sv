class c_22_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_22_5;
    c_22_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111z11x1011z1xx001xzx0zx010x0x0zzzxzxxzzzzxzzxzzxzxxxxzzxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
