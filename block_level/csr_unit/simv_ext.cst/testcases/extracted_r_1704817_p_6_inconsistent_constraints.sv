class c_1704817_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704817_6;
    c_1704817_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx0001x11xzz100x0xz01z0zx01x10xzxxxzxxzzxzzxxxzzxxzzxxxxzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
