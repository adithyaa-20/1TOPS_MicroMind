class c_1701159_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701159_6;
    c_1701159_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz11x11z01z0x1x0xxz0zxzx0z1x01z1zzxzxzzzxxxzxzxzzzxxxzzxzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
