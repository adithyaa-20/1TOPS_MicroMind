class c_1704133_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704133_6;
    c_1704133_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11xx01z101z0xxz1x110z11xzx0zzxxxzxzxxxxxxxxxzzzzzxzzxxzzzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
