class c_291_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_291_5;
    c_291_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10xzxzz11z0zx1x0x00000110z1z1x11zzzxzzzzxzzxxzzxzzxxxzxxxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
