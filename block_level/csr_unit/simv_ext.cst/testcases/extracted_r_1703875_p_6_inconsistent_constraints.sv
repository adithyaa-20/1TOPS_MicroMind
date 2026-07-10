class c_1703875_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703875_6;
    c_1703875_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxx0xzx1z0xx1zz1xx01x1x110x00zxzxxzzzxzzzzzxxzzxzxxzzxxzzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
