class c_1701027_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701027_6;
    c_1701027_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1101xzxxxx0zzz1xz1zz00z011z0010zzxzzzxxxzxxxzxxxxzzxxzzxzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
