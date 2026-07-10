class c_1702030_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702030_6;
    c_1702030_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxxx0zx01xx11zz1x10xx1z1xx1xx00xzzxzzxzzxxzxzxzxxzzzxxxxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
