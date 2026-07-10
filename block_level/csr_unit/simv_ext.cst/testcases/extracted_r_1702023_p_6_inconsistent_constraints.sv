class c_1702023_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702023_6;
    c_1702023_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001x0zz011zx1zzxx10x01z11011z1z1xxxzxzxxxxxzzzxzxzzzxzxzxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
