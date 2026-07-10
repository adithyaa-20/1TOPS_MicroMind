class c_1703452_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703452_6;
    c_1703452_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1010z1z1zx1x0zx0zxx1x01z0x10z1x0xzxzxxxzzxxzxzzzxxzzxzxxzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
