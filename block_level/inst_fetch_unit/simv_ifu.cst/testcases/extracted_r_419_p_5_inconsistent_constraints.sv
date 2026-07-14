class c_419_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_419_5;
    c_419_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0z0xx0x0xx110xx101xzz0x10zz000zxxzzzxzxzxxzzxxzxxxzxzzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
