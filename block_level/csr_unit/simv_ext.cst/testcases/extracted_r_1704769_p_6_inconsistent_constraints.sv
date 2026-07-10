class c_1704769_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704769_6;
    c_1704769_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx1zxzz10xzx10z11z1zzx1xx111xz0xxzxxxxxxxzzzzzxxzzxzzxzxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
