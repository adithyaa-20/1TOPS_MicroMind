class c_1703583_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703583_6;
    c_1703583_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x0z1xx0xxz1zxz1x01z00xzxz00z10xxzxxzzxxxxxxzzxzzzxxxxxzzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
