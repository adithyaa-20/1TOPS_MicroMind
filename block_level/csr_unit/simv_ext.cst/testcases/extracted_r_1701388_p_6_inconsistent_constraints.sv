class c_1701388_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701388_6;
    c_1701388_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zxzxz0zz0x1xzx1zz0xz0z011zx1zzxzzzxxxzzxzzzxxxxzzxzxzxzzzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
