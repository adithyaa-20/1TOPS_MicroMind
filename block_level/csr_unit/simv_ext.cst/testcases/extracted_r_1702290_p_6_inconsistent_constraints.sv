class c_1702290_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702290_6;
    c_1702290_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11z1xz11x1000xxxx0z10100x1x0000zxxzzzxxzxxzxxxxzxxzzzzzzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
