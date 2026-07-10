class c_1704299_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704299_6;
    c_1704299_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx0z00xzz0z0xx01z1z1zxxz11zx11xxxzzzxxzxxzzzzxzzzzxxxxxzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
