class c_1704024_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704024_6;
    c_1704024_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0000z0x0x01zz1zzz110010011xx1xzzxzzzzzzzxxxzzzzxzxxzzxzzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
