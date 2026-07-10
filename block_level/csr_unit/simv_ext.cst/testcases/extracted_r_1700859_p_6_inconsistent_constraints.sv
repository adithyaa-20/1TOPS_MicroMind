class c_1700859_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700859_6;
    c_1700859_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x11xx1x001xz11zzxzz0z1z0010z011xzzzxzxxxxxzzzxzzxxxxxzzzzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
