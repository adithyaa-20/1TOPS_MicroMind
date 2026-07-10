class c_1700949_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700949_6;
    c_1700949_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xxz10xxz00x0111z01zz0000000x11zzxxxxxzxxxxxxxxxzzxzxzxzzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
