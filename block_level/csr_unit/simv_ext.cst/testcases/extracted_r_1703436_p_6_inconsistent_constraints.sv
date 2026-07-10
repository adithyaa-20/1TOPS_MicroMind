class c_1703436_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703436_6;
    c_1703436_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x10x0z0zxx1xzz1000zx0x0zx01z100zzzzxxxzxzxxzxzxxxxzzzzzxzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
