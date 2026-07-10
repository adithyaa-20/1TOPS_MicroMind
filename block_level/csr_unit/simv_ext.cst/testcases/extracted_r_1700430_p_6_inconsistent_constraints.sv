class c_1700430_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700430_6;
    c_1700430_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz10zx0x0z00z1xxxz010z01z0x01xxxxzzzxzzzxxxzzzzzxzxzxzzxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
