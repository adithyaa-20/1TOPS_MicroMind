class c_1700085_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700085_6;
    c_1700085_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0000zzz0z00x11z00z0001zz011zxxzxzzzxxzzzxxxxzxxzzzxzzzxxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
