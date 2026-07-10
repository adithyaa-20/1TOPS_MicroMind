class c_1701948_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701948_6;
    c_1701948_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x0xzx01zxz01z0xx0x1xxxzx1xz0zzzzzxzzzzzzxxzzxxxxxzxzxzzzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
