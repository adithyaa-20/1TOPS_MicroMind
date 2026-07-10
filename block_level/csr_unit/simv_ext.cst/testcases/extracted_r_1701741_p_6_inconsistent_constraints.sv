class c_1701741_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701741_6;
    c_1701741_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01z0xzz0zxxx0xz101zzxz0x0z10z0zzxxxxxxzxxxzxzzxxxzxxxzxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
