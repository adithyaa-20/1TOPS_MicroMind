class c_168_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_168_5;
    c_168_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x0110xzzzxz1100z0zz0x1x00xx0zxzzzxzzzzxxzzxxzzzxxxzxxxxzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
