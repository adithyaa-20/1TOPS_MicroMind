class c_1704700_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704700_6;
    c_1704700_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zx01x0xxx10x1x00xzz1z0011xzzx1xxzzzxxxzzzxxzzzzxxzxxxxxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
