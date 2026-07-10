class c_1703200_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703200_6;
    c_1703200_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x10xx10xzzx01z0x101x1x0xz0xxx0xzzzxzxxzxxzzzxxxzzxzxzzxzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
