class c_1704587_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704587_6;
    c_1704587_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zx1z0110x100z11x1111z11xx1z0xxzzzxxzzzzxxzxzxzxxzxzzxzxzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
