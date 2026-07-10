class c_1701488_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701488_6;
    c_1701488_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x110xxxzx0z0z10xx10x10x00xzzz1x0xxzxxzzxzxxxzzxxxzxxzzxxzzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
