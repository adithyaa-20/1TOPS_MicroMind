class c_1705045_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705045_6;
    c_1705045_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0110x11xxxxzz0zz0x110x1xzx00x1x1zzzzxxzxzxxzzzzxxzxxxzzxzxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
