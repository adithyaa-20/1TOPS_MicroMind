class c_1702821_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702821_6;
    c_1702821_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz0x111z01z11000xxzx00xxxxzx00xzzzzxxzzzxzzzzxzxxzxzxzxxzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
