class c_1703009_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703009_6;
    c_1703009_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xz0zx1xzz11x00z11zz0z01xzxzxz0xxzxzxzxxxxzzzxxzzzxxzxxzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
