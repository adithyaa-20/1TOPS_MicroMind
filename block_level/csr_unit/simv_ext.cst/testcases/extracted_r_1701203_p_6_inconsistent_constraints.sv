class c_1701203_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701203_6;
    c_1701203_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x0zz1z0zxx0100x010001zx110101xzxxzzzzxxzxxxxxxzzzzxxxxxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
