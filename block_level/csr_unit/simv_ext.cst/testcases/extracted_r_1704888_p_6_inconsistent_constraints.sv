class c_1704888_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704888_6;
    c_1704888_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxz10zxzxx00xzzxxx1x1zz0z1z1zx1xxzxxzzxzzzzzzxxzxxxxzxxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
