class c_1704164_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704164_6;
    c_1704164_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzxz0zxz0xx011zxz0zxxxzzx01x01zxxzzzxzxxxxxzxzxxxxzxxxxxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
