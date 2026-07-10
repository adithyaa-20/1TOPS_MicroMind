class c_1703512_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703512_6;
    c_1703512_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0x0z1xx01z1z10xzz1z00xz0z11zxzxzzxzzxzzxzxzxzxzzxxzzxzxzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
