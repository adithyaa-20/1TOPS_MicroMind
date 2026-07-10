class c_1703069_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703069_6;
    c_1703069_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x10z0z0xxzz1zx01z000111zxxzzz1xzzzxzxxxzzzxzxxxxxxzxzzxxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
