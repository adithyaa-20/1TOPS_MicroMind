class c_1700953_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700953_6;
    c_1700953_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z000011z1x1zx01z0x11xz1x0x0x1011xxxzxzzzxzxxxzxxzzxxxzxxzzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
