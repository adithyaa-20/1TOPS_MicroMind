class c_1704654_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704654_6;
    c_1704654_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x01z0xz00zz0100xx0z0x11zz00z101xzzxzzxxzzzxzxzxzxzzxxxzzxzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
