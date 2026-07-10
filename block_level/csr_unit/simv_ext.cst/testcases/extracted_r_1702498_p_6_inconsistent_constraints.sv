class c_1702498_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702498_6;
    c_1702498_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zzx00z0xxz0111zx01zx0xx0110z10xzxxxxxzzzzzxxzxzxxzxxxzzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
