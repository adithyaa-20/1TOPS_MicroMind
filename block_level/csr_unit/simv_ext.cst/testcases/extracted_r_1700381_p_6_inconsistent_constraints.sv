class c_1700381_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700381_6;
    c_1700381_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz00x0z1x01z10xxxx0xzzx1x1xxz110zxzzzxzzxzxxzzzxzzzxxzxxzzxzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
