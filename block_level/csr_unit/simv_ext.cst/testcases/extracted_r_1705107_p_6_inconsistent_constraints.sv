class c_1705107_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705107_6;
    c_1705107_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0000z1z0z11x1zz00011z111z100x0zzzxxxzxxzzzzxzxxxxzxxxzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
