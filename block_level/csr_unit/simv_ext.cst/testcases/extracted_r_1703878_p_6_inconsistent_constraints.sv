class c_1703878_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703878_6;
    c_1703878_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x1zx010z11zz011zx01x0z11z01z10zxzzzxxxzzzzzxxzzzzzzzxzzzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
