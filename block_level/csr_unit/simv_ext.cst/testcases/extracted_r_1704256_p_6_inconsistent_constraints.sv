class c_1704256_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704256_6;
    c_1704256_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx10x0zz0xxzz0xxzxx0zxx1xx1x10z1zzzzzzzxzxzxxxxxzxzxzxxzzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
