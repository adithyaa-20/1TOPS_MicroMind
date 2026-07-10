class c_1704532_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704532_6;
    c_1704532_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x1zx11xxzx0x0x11x10zz101xx010x1xxxzzxxzzxzzzxxxzxxxzxxzxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
