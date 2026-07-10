class c_1702303_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702303_6;
    c_1702303_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010xx001xxzx1zz0zz01z111zxx1x0xxzxxxxxzzxxxzzzxxzzzxxxzxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
