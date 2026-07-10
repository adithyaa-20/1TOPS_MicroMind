class c_1703987_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703987_6;
    c_1703987_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zx111z010x0xz0xx11zz00z010xzz0xzxxxxzxxzzxzxzzzxxxxzzxzxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
