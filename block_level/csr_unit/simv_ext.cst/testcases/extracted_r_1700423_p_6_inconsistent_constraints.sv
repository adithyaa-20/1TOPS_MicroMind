class c_1700423_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700423_6;
    c_1700423_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z1xx10110zz1x0zz1z10z1z0x1001xxxxxxzzzxxzxxxxxzxzxxzzxzzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
