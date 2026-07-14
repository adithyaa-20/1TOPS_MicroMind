class c_59_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_59_5;
    c_59_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x011zzxz10zx1z0000xx000xx1000zxxzzxzxxzxzxzzzzzzzxzzxxzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
