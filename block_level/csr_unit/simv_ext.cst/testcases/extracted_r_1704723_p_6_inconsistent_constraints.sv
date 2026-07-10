class c_1704723_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704723_6;
    c_1704723_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0x00zz10zz1zz0zz0z11x01z1110x0xzzzxzzxzxxzzxxzxxzxxzzzzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
