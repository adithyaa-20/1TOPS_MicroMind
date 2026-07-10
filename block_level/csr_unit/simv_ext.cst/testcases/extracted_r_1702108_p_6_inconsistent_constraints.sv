class c_1702108_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702108_6;
    c_1702108_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x10zzz1xx1xz0z0z00zx1z0z01zxz1zzxxzxzxxxxxxzxzzzxzzzzzxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
