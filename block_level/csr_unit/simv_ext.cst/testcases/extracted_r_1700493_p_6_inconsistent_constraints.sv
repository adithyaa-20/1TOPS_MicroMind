class c_1700493_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700493_6;
    c_1700493_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx0zxz0110x01z10x10x0z11x0000xzxxzzzzxzxzzzzxxzzzzxzxzxxxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
