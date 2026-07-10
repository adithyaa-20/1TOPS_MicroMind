class c_1703995_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703995_6;
    c_1703995_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx01z1010x0001zxxzx01z000111zz1xzzzxxzzxxxzxxzxzxzxxxxzxzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
