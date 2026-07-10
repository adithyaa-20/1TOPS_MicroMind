class c_1701040_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701040_6;
    c_1701040_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx001xx0x0z0x1x1z0xx1z1111zzx10xxzzxzzzzxzxzxxxxzxzzxzzxzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
