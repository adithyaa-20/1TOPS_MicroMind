class c_1703642_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703642_6;
    c_1703642_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx0zzz11xxzz0xxz11z1z01x0zxzz00xzxzxxzzzzxxxxzxxzxxxzxzxxxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
