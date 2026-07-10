class c_1702691_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702691_6;
    c_1702691_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1001x1x1x0z0xx1x1x0zx101x0xx1x1zzxzzxzzxzxxxxzxzzzxxzxzxzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
