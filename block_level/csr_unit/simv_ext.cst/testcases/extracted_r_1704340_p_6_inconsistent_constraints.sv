class c_1704340_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704340_6;
    c_1704340_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxzz01x0z10xxzz0xzx01z0x1xxz10zxxxxxzxzxzzzxzxzxxzzxxzzzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
