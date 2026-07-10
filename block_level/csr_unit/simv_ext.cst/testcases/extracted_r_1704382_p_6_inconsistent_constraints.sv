class c_1704382_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704382_6;
    c_1704382_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1x11zx0x0zzxxz1zx10zzz0x00zx1xzxzxxxzzzxzxzzxxxxxxxzxxzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
