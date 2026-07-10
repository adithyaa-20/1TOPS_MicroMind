class c_1704885_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704885_6;
    c_1704885_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xxx1x01x0zx00zxxx0zx01z11xzzz1xxxxxzzxxxzxxzxxzzxxxxzzxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
