class c_1702120_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702120_6;
    c_1702120_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zx1zzxxxx001z1z11x1x0x1z0zz1zxzzxxxxxzzzxzzxxxxxzzxzzzxzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
