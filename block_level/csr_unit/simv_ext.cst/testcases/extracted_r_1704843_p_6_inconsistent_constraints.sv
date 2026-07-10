class c_1704843_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704843_6;
    c_1704843_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110zxxxz11x011x10zx111xzz1zx0x1zxxzxxzxxxxzzzzzxzzzzxzzzzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
