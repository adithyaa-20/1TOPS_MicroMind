class c_1704668_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704668_6;
    c_1704668_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001xz01xx1x00zzz1x1zx111x101x0z0xzzxzxzzxxxzxxzxxxxzzxxzzzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
