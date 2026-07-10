class c_1701183_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701183_6;
    c_1701183_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11z0011zxx0000zx01zz0xxz101zxzxzzzxzxxxzzxxxxzzxxxzzxxxzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
