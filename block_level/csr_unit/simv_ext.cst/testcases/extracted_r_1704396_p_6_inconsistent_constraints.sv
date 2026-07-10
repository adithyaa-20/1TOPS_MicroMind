class c_1704396_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704396_6;
    c_1704396_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z01x00x000zzz01z10zxzz11z00z001xxxzxxxxxzxxzzxxzxxzzxzzxzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
