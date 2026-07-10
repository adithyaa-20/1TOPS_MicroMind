class c_1702230_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702230_6;
    c_1702230_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzxx1z0zx1zz1zxzxz0xzx01z0xxz10zzzxzzzxzzzzxzxxzxzzzxxxzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
