class c_8_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_8_6;
    c_8_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx0zxxz01z0zx00011xzz0zxzxxz00zxzzzxzxzxzxxzzxxzxxxxzzzzzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
