class c_1700570_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700570_6;
    c_1700570_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z1x1z00x0000z11x1x000zx10xxzx0zxxzxxzzxzzzxzzzxxxzzxxzxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
