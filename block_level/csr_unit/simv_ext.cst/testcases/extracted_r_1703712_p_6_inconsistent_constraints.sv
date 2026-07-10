class c_1703712_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703712_6;
    c_1703712_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z0xx1xxxx11xzx11zx01z1xxx1zxx0zzxxzxxxxxxxzxzxzxzxxzxxzxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
