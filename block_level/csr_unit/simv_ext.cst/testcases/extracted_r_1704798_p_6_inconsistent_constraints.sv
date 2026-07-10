class c_1704798_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704798_6;
    c_1704798_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xz01z01xzxx0xxzz11z01xx1zz0x10xxxxzxzzzzxxzzzzzzxxxxzxxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
