class c_1703437_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703437_6;
    c_1703437_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z10x1z1011x11z01z0z0xzzx1z0x011zzxzzxzzzxzxxxxzxzzzzxxzzxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
