class c_1701900_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701900_6;
    c_1701900_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx1x01z11x11xx1zzx00z0101zx10zzxxxxxxxzxxxzzxxxzxzxxzxzxzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
