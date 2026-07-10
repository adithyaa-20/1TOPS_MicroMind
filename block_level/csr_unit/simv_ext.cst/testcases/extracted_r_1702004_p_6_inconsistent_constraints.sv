class c_1702004_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702004_6;
    c_1702004_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0111zzz11zx0zxz0x00zz1x011xz1z1zzxzzxxzzzzxzxxxxxzzzxzzzxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
