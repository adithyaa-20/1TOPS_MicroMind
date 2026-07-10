class c_1701533_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701533_6;
    c_1701533_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01111z0110110zz1xzz0x0x1x1zx1x0zzxzzzxzzxzzzxxxxzzxxzzxxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
