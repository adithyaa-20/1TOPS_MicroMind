class c_1704531_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704531_6;
    c_1704531_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zzz0xzz011zxzz00111xxxzx001x01xzxxzzxxxzzxxzzxxxxzzzxxxxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
