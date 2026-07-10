class c_1704868_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704868_6;
    c_1704868_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xx0x1110111zxzzz00x1x10zzxzxz1xzxxzzxzzzzxzzzzzzxxxxzxzzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
