class c_1704155_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704155_6;
    c_1704155_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx00xx000zxx100z01z10zz011001xzxxzzxzzzzxxxzzxxxzzzzxxxxzxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
