class c_1704782_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704782_6;
    c_1704782_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxxz0xzz11z0z1zxzzz0x01z0101xx0zzzzzzzxxzxzzxzxxzzzzzzxzzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
