class c_1704645_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704645_6;
    c_1704645_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx01z010zz0xxzz0x11z0zxxx1x1zz1xzzzzzzzxzzxxzxxzzxxzxxxxxzxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
