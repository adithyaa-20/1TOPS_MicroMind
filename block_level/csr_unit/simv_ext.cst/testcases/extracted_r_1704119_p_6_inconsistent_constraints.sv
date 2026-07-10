class c_1704119_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704119_6;
    c_1704119_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzz1xxxxxxx01xz1xz0000z10zx00xzzxzxxzzxxzzxxzxxxzzzzzxzxzzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
