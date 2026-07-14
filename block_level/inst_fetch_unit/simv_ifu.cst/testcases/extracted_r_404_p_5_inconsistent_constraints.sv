class c_404_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_404_5;
    c_404_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxzz0xzxzxz01x0x11111z011xx0zz00zxzzxxxxxzzxxzxxzxxzxxxxzxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
