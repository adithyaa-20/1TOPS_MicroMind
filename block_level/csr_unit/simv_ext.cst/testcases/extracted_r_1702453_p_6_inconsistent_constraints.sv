class c_1702453_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702453_6;
    c_1702453_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z11xx0z0010x0zxxz111xzzx01111zzxzzxxxzxzzzxzxzzxxzxxxzzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
