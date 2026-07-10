class c_1704284_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704284_6;
    c_1704284_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0111x1xzxxzxzz11zzzz11zxzz01z1zxzzxxxxxxxzzxzxxxzxxxxxxzzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
