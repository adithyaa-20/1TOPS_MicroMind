class c_1704069_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704069_6;
    c_1704069_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxz0z0z0111xz0zzz01xzzxzx1x0xz0xxzxzxxzzzzxxxxxzxxxzzxzzxzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
