class c_1703111_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703111_6;
    c_1703111_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01x01xx1z00x1xx1z1zz0xzx01xx1z0zxzzzxzzzxxzzzzzzxzzzzxzxxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
