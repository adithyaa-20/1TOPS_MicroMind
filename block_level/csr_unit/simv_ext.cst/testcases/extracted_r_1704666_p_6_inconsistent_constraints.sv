class c_1704666_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704666_6;
    c_1704666_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1z11z00z0xx1111010xx1101zx01z0xxzxzxxzzxxzxzxxxxxxzxxzzzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
