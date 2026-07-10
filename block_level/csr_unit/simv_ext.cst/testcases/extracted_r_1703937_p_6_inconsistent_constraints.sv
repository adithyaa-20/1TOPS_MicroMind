class c_1703937_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703937_6;
    c_1703937_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z01zzz1x01010x0xx0x01011x01z01xzzxxzxxzzxzxxzzxzzxxxzzzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
