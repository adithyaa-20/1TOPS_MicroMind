class c_1702171_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702171_6;
    c_1702171_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x010x11z1z1x1xzx1zxz0z1zz0101x1xxxxxxzzzxzzzxzzxzzxzxxxxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
