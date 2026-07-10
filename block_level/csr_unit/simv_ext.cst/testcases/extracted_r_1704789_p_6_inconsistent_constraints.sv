class c_1704789_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704789_6;
    c_1704789_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz11xx0zz00x0zx0xxx0x111zx1zz111xzzxxzxxzzzxzxxxzzxzxzzxxzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
