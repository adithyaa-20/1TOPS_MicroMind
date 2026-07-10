class c_1701965_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701965_6;
    c_1701965_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x111zxzzz0x0zzz01x1xx0z10zzz1110zzzxxxzxxxxzxxzxxzzzxzxxzzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
