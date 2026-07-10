class c_1704891_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704891_6;
    c_1704891_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0001x101001zz01zz1x1xxz00zxz0xzzzxzzxzxxxxzxxzzxxxzzxzzxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
