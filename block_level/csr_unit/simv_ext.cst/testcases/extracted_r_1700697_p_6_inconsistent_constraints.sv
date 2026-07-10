class c_1700697_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700697_6;
    c_1700697_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzzxz0z0zzz0xzz01xz1x0x00zz01zz0xxzxzxzzxzxzzzzzzxxzzzzxxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
