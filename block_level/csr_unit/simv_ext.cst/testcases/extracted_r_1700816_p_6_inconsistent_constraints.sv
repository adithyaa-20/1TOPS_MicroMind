class c_1700816_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700816_6;
    c_1700816_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx0x10z01x01z1xzz0x011zz00zz11zxxxzzxzxxxxzxzzzxzzzzzxzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
