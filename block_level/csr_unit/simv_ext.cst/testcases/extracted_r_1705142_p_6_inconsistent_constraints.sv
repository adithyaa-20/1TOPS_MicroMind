class c_1705142_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705142_6;
    c_1705142_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x1x01z11x1000zx00zx101zxzxxzz0xzxzzzzxxxzxxxzzxxzxzzzxzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
