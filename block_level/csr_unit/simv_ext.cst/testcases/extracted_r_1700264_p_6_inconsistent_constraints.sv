class c_1700264_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700264_6;
    c_1700264_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0011zxzzx0zzxx00x1x10zz0xxzxxzzzzzxxxzzxzxzxxzxxxxzxzzzzxxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
