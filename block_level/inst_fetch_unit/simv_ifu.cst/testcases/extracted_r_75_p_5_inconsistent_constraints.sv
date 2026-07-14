class c_75_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_75_5;
    c_75_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz1x1x11z110zxzz0zx1z1zxx01xz101xzxzxxxzxxxzxxzzxxzzzxxzzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
