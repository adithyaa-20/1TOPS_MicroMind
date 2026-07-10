class c_1703191_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703191_6;
    c_1703191_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z1xx00100z100000110xzx0zz11z10zxzxzxxzzxxzxzzxzzzxxzxzzxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
