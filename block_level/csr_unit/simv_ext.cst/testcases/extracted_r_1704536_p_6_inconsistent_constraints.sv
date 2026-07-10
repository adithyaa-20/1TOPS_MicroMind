class c_1704536_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704536_6;
    c_1704536_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z11z11zz0011xxz0z0xzz1zx0z0z01zzxzzzxzxzxxxzzzxxxzxxxxxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
