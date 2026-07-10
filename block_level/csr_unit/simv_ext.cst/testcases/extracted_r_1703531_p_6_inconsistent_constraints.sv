class c_1703531_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703531_6;
    c_1703531_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01z11z0000x0x1xz0zx01x0z1zzx0x1zxzzxzzxzxxxzzxxxxzxzxzxxzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
