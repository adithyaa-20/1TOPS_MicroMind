class c_1704312_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704312_6;
    c_1704312_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxzx0000zx10zz00x0zzxz1110xx00xxxxzzzxxzzxzxxxzzxzzxzzxxzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
