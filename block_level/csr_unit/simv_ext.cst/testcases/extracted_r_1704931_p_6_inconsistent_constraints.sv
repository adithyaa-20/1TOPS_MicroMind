class c_1704931_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704931_6;
    c_1704931_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x101x00zzz01z0x0x111x000z1xx0011xzzzxxxzxzzxxxxzzzxxzzzzxzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
