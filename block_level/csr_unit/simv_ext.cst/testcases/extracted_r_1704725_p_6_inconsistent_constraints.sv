class c_1704725_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704725_6;
    c_1704725_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10zzxzz0xx1zx11zx011zx1zzzx1111xxxzzxzzxxzxzxxzzzxzzxzxxzxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
