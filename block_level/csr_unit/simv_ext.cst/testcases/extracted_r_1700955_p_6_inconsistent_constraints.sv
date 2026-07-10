class c_1700955_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700955_6;
    c_1700955_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxzzxx01110z1zx1z0x01001x0z0xx0zzzzxzzzzxxxxxxxzxzxzxzzzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
