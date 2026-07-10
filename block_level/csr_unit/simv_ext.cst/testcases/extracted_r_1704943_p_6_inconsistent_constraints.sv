class c_1704943_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704943_6;
    c_1704943_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x111x0zz01z00zx1z0101x1000xxx0z0xxzxzzzxxxxxxzzzzxzxzxzxzxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
