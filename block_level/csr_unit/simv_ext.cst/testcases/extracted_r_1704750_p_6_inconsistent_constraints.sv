class c_1704750_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704750_6;
    c_1704750_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10zxzx1zzxzx1xx1z1zzx0x11x01z0xzxxxzzxxzxzxzzzxxxzzzzxxxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
