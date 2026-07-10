class c_1703707_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703707_6;
    c_1703707_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000z010000110z0x010x0zz11000z0z0xxzxxxzxzzxxxxzxzzxxxxzzzxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
