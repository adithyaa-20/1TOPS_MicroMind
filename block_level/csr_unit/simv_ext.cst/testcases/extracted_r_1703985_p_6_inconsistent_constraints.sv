class c_1703985_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703985_6;
    c_1703985_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz10xx1zz11zz0x10z01zz00zx1zz11zzxzzzxzxzxxxxzzzzxzzzzxzxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
