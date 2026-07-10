class c_1704190_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704190_6;
    c_1704190_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zz0xzzx1z1z0zx11x0010zz01z000zxxxzxzzxzxxxxxxzxzxzxxzxxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
