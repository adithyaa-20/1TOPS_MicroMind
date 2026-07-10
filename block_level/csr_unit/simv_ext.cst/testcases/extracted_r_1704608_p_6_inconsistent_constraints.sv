class c_1704608_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704608_6;
    c_1704608_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx10z0xz1z0z01z0z1z0x10zzxzz11xxxxxzzzxxxzxzzxxzzzxxxxzzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
