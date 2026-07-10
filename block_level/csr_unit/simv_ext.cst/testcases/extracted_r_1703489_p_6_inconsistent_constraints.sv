class c_1703489_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703489_6;
    c_1703489_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101x11x110111zxz0011zxx0x1110101xxxzxxxzzxzxxzxzxzxzzzxzzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
