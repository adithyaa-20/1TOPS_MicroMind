class c_1702906_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702906_6;
    c_1702906_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxzz11xx01x01z1zx0x11x1x0z000xz0xzxzxxzxxzxxxxxzzxzxxzxxzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
