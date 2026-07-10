class c_1704590_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704590_6;
    c_1704590_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx01z01xx1x0z0zx00z0x1z11x1z10z0zxzzxzzzxxxzxxxxxzzzzzzxzzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
