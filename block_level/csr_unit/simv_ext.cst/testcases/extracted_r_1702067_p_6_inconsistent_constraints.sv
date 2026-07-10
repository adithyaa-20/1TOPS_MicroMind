class c_1702067_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702067_6;
    c_1702067_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z1010101x11xzxxx01z0x0x1zxz0xxxxxzxxzzzzzxxxxzzzxxzzzxzzxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
