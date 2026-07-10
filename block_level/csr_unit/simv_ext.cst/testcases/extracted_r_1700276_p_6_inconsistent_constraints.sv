class c_1700276_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700276_6;
    c_1700276_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0xxzxz10xx0zz1x10z0z00z011zz1xxxxzzzxxzzxxzzxzxzzxxxzxzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
