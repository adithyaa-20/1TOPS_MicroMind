class c_1704066_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704066_6;
    c_1704066_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x11xzx00zz11x0x0x011zz0z0zx0xzxzxxxxxxzzxzzxxxxzzxzzxxzxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
