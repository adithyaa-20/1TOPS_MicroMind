class c_1702737_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702737_6;
    c_1702737_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zz11zzz10z10zxx1xx00z10xx00z00xzxzzxzxzzzxzzzxzxxxxxzxzxzzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
