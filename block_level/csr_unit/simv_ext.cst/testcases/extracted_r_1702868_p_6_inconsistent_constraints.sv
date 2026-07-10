class c_1702868_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702868_6;
    c_1702868_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz0z00xz100010x00110z000000zz00xzxxzzxxxxzxzzzzzzxxzzzxxzzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
