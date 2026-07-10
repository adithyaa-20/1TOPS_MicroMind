class c_1704953_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704953_6;
    c_1704953_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100zz0x11x00100z1xx1zxx0z0011011zzxzzzxzxzzxxxxzxzzzzxzzxzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
