class c_1702042_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702042_6;
    c_1702042_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx11zx11z10x00z00111xx01z11x10zxzzxzxxzzxxxxxzxzxxzzxxzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
