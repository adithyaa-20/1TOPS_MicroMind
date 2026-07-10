class c_1703965_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703965_6;
    c_1703965_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxz1z0zz11zxxz00x11z1x00z0z00xzzzxxxzzzzxzzzxxzxzxxxzxxzzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
