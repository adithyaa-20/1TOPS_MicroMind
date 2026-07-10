class c_1701843_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701843_6;
    c_1701843_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110zxzxz0xx0z0x1z010xz01xx1zzzzzxxzxzxzxzzzxxzzxzxxzzxzxxxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
