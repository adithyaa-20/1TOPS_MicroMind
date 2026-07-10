class c_1703624_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703624_6;
    c_1703624_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0xxxxz011x01z000zx1x00000xz111zxxxzzxzzxxzxxxzzxzzxxzzxzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
