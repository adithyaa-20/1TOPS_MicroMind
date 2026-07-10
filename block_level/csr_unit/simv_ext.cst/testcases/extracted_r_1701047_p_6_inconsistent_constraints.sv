class c_1701047_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701047_6;
    c_1701047_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xzx01z0zx011xzzx0z1zzxxxzzz0xzxzxxzxzxzxxxxxzxzxxxzxxxxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
