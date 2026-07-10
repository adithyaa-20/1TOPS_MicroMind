class c_1703754_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703754_6;
    c_1703754_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x01z0z01zx1x10zxxxzxz11z011x010xzxxxzxzxzzxzxxxxzxxzzzxxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
