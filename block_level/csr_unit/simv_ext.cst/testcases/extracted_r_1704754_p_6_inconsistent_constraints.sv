class c_1704754_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704754_6;
    c_1704754_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111z1xzz00001000z10z0zx01xzzzxxzzzzzxxzxzxzzzzzxxxzxxxxzxzxzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
