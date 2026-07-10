class c_1704563_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704563_6;
    c_1704563_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz00z11z110xx1x01xz0xx010110zx0zzxxxzxzzxxxzzxxzzxxxxzxzxzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
