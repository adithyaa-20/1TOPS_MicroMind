class c_1704229_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704229_6;
    c_1704229_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x01z01111z00zzx101xz1xzz01z1zzzzxzzxxzxxzxxxzxzzxxxxzxzxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
