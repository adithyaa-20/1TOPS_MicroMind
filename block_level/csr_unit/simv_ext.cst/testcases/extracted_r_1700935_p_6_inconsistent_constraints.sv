class c_1700935_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700935_6;
    c_1700935_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxx1z0111xxzx11zzz0zx11110zx11zxxxxzzxzxzzxxxxzxzxzxzzzxxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
