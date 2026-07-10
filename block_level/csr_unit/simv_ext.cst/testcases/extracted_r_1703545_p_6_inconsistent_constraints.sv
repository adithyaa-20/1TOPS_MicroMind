class c_1703545_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703545_6;
    c_1703545_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x1zx01z1z01xzxzz0zxx1x111zxzx0xzxzxxzxxzxzzxxxzzxzxzzzxzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
