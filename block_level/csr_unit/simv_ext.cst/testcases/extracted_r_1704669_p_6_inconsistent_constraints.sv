class c_1704669_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704669_6;
    c_1704669_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xz0011z0x1xz0zzxx11zx0zz1x100xzzxxxxzzxxzzzxzxxzxxxxzxxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
