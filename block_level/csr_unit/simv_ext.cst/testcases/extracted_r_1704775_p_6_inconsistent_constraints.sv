class c_1704775_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704775_6;
    c_1704775_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx111xxz11000zx10010x01zxx00zx1zxxzxxxxxzxxxxzxxzzzxzzxzzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
