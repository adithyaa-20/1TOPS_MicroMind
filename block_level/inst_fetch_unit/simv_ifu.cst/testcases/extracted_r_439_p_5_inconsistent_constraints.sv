class c_439_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_439_5;
    c_439_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx0xz00zxzx0x1001z0x01xzz1z10xxxxzzxxxxxxzzzzzzxxzxxzxxzzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
