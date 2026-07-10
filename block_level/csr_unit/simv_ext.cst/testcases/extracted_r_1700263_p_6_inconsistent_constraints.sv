class c_1700263_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700263_6;
    c_1700263_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxx0xzz0x1xzxzxx01z01x11011zx01zzxzzxzzxxzxzxxxzzxxxzzxxzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
