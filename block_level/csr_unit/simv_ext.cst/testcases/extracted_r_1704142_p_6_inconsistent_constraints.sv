class c_1704142_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704142_6;
    c_1704142_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x00z011zzz0xzx10z00xzzxxz01z11xzzzxzxzzzxxzxzzxzxzzxxxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
