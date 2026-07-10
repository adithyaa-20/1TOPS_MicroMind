class c_1703412_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703412_6;
    c_1703412_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x11xzx1101z1xzz1x1x0xzz0z01z10xzxzxxxxzzzzxzxzxzxxzxxzzzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
