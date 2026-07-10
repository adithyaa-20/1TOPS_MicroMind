class c_1704638_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704638_6;
    c_1704638_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0011zx1z10z0zz0zzz11x1z00x0zxzxzxzxzzzxzzzxzxzzxxxxzxxzxzxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
