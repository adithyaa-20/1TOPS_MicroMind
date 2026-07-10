class c_1703851_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703851_6;
    c_1703851_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz10xx0zxz1x11z110z0zx100xx0xx1xzzxxxzxxzxzzzxxxxzzzxzzxxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
