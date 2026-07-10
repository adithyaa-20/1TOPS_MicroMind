class c_1703159_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703159_6;
    c_1703159_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zx01z101zxx1zz1zzx01zxxxxx1x10zxzxzzzxzxzzzxxzxzxxxxxzzxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
