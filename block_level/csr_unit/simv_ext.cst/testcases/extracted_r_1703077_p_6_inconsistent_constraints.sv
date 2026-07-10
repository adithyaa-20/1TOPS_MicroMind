class c_1703077_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703077_6;
    c_1703077_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzz1x01x01z1xzz1xz0zzx1xx0x0zx0zxxzzxzxzzxxzzxzxzzxzzzzzxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
