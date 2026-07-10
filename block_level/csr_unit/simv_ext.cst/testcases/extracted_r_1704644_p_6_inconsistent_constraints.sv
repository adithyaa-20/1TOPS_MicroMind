class c_1704644_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704644_6;
    c_1704644_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "111zx0xzzzz010xzzxzx0z0xx01x1z0xxxxxxxzzxxxxzxzzxxzzzxzxzzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
