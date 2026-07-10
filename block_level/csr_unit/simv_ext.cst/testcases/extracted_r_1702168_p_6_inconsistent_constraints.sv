class c_1702168_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702168_6;
    c_1702168_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10z01zz00x00x1110xz1100000zx1z1zzxxzzxxzzxxzxxxzzzzxzzxxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
