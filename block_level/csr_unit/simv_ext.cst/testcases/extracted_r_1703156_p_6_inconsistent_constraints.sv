class c_1703156_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703156_6;
    c_1703156_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z0x101z1zz1x1xz0x01x0x1x01z0xzzxxzxzxxzzxzzzzxxzxxzxxzzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
