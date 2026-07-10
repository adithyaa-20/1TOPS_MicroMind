class c_1700419_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700419_6;
    c_1700419_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xzx01z0x11zxzzz01xxxz1zzz10x00zxxxxzzxxzxxxxxxxzxzzzxxzxzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
