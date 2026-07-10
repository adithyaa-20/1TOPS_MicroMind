class c_1704451_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704451_6;
    c_1704451_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxz11xx1x1z1x01z0xz1x11z0x1z00zxxxxxxzzxzzzxzzxxzzzzxzxzxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
