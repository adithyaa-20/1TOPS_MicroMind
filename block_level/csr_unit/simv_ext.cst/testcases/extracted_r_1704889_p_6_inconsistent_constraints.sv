class c_1704889_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704889_6;
    c_1704889_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01z1x1110xxz0zz1zx1000xxzxx1101xzzzxxxzxxxxxzzxzxxzzzxzzzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
