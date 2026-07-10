class c_1700447_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700447_6;
    c_1700447_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zxx01zzzx0z000xxz11zz10z0zx1zzxzzxxzzxzzxxxxzxxxxxzxzxzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
