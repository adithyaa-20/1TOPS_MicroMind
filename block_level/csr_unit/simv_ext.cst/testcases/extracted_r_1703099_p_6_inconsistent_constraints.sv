class c_1703099_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703099_6;
    c_1703099_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xx00xxxxx1zzxxz0zz0zx10x00z1xxxzzxzzxzxzzzxzzxxxzzzxzxzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
