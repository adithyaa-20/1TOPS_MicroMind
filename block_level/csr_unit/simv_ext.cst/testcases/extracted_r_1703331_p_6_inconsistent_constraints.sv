class c_1703331_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703331_6;
    c_1703331_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z0x01010z01z0zxxz01z0zxxz0x0zxzzxzxxxzzxzzxzxzzzxzzxzxxzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
