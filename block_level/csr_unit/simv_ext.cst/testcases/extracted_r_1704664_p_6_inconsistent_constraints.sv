class c_1704664_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704664_6;
    c_1704664_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx001x001zx10xx1100x11xx1z100zzzxzzxzzxxzzzxzzxzzxzxxxzxxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
