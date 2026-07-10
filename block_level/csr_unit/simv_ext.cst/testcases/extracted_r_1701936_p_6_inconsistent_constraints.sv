class c_1701936_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701936_6;
    c_1701936_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11z1zz1xzz0x0xzxx01z1x1zzx1zzzzxxxxxzzzzxzxzxzxxzzxzxxzxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
