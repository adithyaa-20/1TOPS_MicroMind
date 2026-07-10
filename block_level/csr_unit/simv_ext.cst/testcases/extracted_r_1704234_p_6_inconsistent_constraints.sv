class c_1704234_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704234_6;
    c_1704234_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0z00xxz10xxz01z01zz1011xzzzx0zxxzxzxzxxzxxzzzzxzzzzxxzzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
