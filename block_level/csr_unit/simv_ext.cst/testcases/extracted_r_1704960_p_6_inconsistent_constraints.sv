class c_1704960_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704960_6;
    c_1704960_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z001zx0xxz0xx01zxz1x1x11x00x0011xxxzzzzxxzxxxzxzxxxxzxxxzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
