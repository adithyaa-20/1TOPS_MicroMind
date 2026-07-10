class c_1700967_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700967_6;
    c_1700967_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0zx1zzz0x100z100x1z0xz0zzzzz0zxzzzzxxxzzxzxxxxxxzxzxzxzzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
