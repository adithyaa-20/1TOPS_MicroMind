class c_1700384_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700384_6;
    c_1700384_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxz1zx01z0xx1x10x001xxx0zz10zz0zzzxxzxxzxzxxzxzzzzxzzxzzzxxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
