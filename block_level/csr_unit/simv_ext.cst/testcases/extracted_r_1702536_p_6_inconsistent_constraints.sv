class c_1702536_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702536_6;
    c_1702536_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zzx00z01z0z0xz00x00zx10xz01z01xzzxzxzzzzzzxzxzzxxzxzzzxxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
