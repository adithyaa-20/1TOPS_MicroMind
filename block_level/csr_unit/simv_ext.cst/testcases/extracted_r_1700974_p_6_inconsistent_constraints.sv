class c_1700974_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700974_6;
    c_1700974_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx0xxx0zz1zx1zz001000x110z1x00xxxxxzxzxxzxzzzzxzzzxxxxxxzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
