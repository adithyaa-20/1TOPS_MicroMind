class c_1700331_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700331_6;
    c_1700331_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01zxzx0z0xzxx01z0x1z1x10z01zzzzzzxzxzzzzzxxzxzzzzzxzxxzxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
