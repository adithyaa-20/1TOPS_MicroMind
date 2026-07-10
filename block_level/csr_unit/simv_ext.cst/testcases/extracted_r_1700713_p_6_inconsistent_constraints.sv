class c_1700713_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700713_6;
    c_1700713_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz00zzzx1x0x110zx00011zz0xxz11zxzxxxxxxzxxzxzxxxzzxzxxxzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
