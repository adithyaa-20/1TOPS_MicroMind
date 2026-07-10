class c_1703122_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703122_6;
    c_1703122_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01100zzzx1zzx1x1001zx01z1x0z1x1xxxxxzzxzxxzxxzxzxxzzxxxxzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
