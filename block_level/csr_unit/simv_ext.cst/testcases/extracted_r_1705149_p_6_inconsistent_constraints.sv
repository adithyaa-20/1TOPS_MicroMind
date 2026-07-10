class c_1705149_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705149_6;
    c_1705149_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz1xzzz011zzzxz1xzx0xx0z1x10xx1zxzzxzzzzzxxzzzzxzxzxxzzxzxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
