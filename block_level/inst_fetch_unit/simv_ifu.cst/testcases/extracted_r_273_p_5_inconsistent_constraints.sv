class c_273_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_273_5;
    c_273_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01000xz0000xzz0z0zxxzzx1x0xx0zxzxzxzxxzxxzxzxxzxzxxzxxxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
