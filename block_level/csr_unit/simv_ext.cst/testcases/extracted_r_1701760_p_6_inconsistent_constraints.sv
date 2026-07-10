class c_1701760_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701760_6;
    c_1701760_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1xzz10001x1z11z010zz1x1zxzxx1zxxzzzxxzxzxxzzzxzzxxzzxzxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
