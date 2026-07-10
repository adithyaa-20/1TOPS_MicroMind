class c_1704221_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704221_6;
    c_1704221_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx011z0xx0xx10zzz1x01xx11x0x11x0xxzxxxxxzxxzzzzxxxxxxxxzzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
