class c_1705062_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705062_6;
    c_1705062_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zx100xxx0xx01011z1xzxx1zxz0x01zxxzxxzxxxzxzxxzxxxzxzxzxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
