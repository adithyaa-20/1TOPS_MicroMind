class c_1701336_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701336_6;
    c_1701336_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11zx01z0z00z0x1001xzx1xxz11zzzzzxxxxzzzxzxzxzxzzxzzzxzzxzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
