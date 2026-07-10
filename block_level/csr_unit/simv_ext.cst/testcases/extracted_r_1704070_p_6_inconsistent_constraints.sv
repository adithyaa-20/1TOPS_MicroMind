class c_1704070_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704070_6;
    c_1704070_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz11xzxx01x00x1xz0xxzxzxzz0xz00zxzzxxxzzzxzxxxxxxzzzxxzxzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
