class c_1704576_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704576_6;
    c_1704576_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z10100xzxxz000xz01z01xxzz0xzz0zxxxzxxxzxxzxxzxxxzxxxxxzzxxxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
