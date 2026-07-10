class c_1700073_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700073_6;
    c_1700073_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0z011xxx1xz0zxxz1x1z0zzzz0xx0xxxxzzzxxzzzzzzxzxxzxzzxxzzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
