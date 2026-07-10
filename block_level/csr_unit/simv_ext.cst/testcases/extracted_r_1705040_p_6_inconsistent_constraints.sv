class c_1705040_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705040_6;
    c_1705040_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xxx0z00x0x11x10011zz0x01zx0x01xzxxzxzxzxxzzxxzzzzzxzzzzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
