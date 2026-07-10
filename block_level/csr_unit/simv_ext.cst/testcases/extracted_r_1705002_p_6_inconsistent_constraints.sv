class c_1705002_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705002_6;
    c_1705002_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101zx11zxxxx011x0z0x01z00x010000xzzzxzzxzzzxxzxzzzxxxxxxxzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
