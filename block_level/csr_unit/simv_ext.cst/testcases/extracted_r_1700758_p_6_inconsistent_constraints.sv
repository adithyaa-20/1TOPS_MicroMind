class c_1700758_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700758_6;
    c_1700758_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz0001zxzz0zx11xzx01z0x1x0z0xz0zzzzxxxxxzzxxzxxzxzxxzzxxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
