class c_1703607_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703607_6;
    c_1703607_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x0001xx1z0x0zzz01z111x010xzxz0zxxxzzxzzxxzzzxxxxxxxzzzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
