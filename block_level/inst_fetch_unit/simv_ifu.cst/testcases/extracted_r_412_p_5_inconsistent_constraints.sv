class c_412_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_412_5;
    c_412_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xzz00zx1zzxz0z0xzx10zxz0xx1z01zxxxzzxzxxzzzxzxzxxzxxxxxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
