class c_1704436_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704436_6;
    c_1704436_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0101z111zzzxz0zz0x000zx0xxz011zxxzzzzzzzzzzzzzzzzxxzzzzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
