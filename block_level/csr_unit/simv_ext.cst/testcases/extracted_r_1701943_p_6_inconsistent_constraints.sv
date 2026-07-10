class c_1701943_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701943_6;
    c_1701943_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz11zx0zz0x1xx00zx0110z111x01xxxxxxxxzxzzzzzxzxzxxzzxxzzxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
