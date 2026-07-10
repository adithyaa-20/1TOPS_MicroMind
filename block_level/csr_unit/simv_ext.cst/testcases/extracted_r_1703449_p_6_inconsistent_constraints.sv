class c_1703449_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703449_6;
    c_1703449_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11x011xxxzxx1zz00z0zx1x01z1zxzxxxzzxxzxxzzzzzzxxzzzzzzzxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
