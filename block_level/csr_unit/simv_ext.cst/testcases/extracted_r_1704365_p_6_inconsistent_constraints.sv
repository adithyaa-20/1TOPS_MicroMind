class c_1704365_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704365_6;
    c_1704365_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0111zz0xzz1z0xzzzz01zxz00zx0z0x1xxxzxzxzzxxzzxxxxxzzxxzzzxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
