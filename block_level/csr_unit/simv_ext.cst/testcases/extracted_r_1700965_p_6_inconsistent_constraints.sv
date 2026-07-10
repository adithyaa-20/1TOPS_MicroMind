class c_1700965_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700965_6;
    c_1700965_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0x000101zzxzz1x00xzxx1xzx1xx1zzzzzzzzxzxzzzxxxzzzxxzxxxzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
