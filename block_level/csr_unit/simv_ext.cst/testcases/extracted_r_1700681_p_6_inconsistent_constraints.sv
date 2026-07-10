class c_1700681_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700681_6;
    c_1700681_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x00zxx0xxz01x1zz1x000xx1zx110x1xzxzxzxxzzxxzzxzxzzzzxzxxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
