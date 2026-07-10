class c_1700250_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700250_6;
    c_1700250_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz01zxz0010z0010z1z001xz11zx10xzzzzzzzxzxzxzzzxzxxzzxxxxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
