class c_410_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_410_5;
    c_410_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zx1x11x0zxz1x1zxzz00zxx100xxz0xzxzzzzzzzzxxzzzxxzxzxzxzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
