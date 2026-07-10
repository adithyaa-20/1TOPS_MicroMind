class c_1704410_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704410_6;
    c_1704410_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzzzxz11x010xx0111zx1zxx01z0xz0zzzxxxzxzxxxxxxxxxzzxzzzxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
