class c_1704873_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704873_6;
    c_1704873_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10x11x1xxzz0x011zxzzz0x00x01z0zzzzzzxzzzxzxxzxxzzxzxzxzxzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
