class c_1704301_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704301_6;
    c_1704301_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011x0xzz01z01z1x100zz110x10z1x1zxxzzzxxxzzzzzxzxxxxxxxxzzxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
