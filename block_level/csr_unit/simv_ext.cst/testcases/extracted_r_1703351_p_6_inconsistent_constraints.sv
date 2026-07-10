class c_1703351_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703351_6;
    c_1703351_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zxx1xzz0x1z11zz0011z01x1x10z11zxzzzzxxzzzzzxzxxzxxzzxxzxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
