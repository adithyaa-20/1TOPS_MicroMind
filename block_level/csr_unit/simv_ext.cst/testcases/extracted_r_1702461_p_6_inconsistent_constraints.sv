class c_1702461_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702461_6;
    c_1702461_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xx01z0x0z00x10000z1110z0x1z1zxxxzxxzxzxzzzxzzzzzxzzxxxxxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
