class c_1705064_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705064_6;
    c_1705064_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z11xx1zzx1zz011zz00z01x1z0010xzzzxxzxxxzxxxxzzxxxxzxzzzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
