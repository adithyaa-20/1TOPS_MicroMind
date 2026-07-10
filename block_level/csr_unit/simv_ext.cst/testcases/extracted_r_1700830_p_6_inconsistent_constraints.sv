class c_1700830_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700830_6;
    c_1700830_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z10x11zx1zzz0000x1x0z00z1z100zxxxzzzxxzzzxxxxzxxzzxxzzzzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
