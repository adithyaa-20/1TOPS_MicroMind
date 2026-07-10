class c_1702919_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702919_6;
    c_1702919_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz0xzxx01xx0x0z0z011zx0z00z1zz1zzzzzzxxxxzzzzxzxxzxxzxzzzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
