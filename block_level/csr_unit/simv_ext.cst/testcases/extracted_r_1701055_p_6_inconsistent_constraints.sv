class c_1701055_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701055_6;
    c_1701055_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01x1z0zxz1zz0z0x00zz01z10zzz0x1xxxxzzxzxxxxxxzxxxzzxxxzzxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
