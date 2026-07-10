class c_1700787_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700787_6;
    c_1700787_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100x0x0z0z100x1xx000z0100x01z0x1zzzzxxzxxxzzxzzzxxxxxxxxxxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
