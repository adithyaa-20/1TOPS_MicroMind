class c_1703855_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703855_6;
    c_1703855_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxz1zz0x1z0x01zzz100zxz010z00xzxzzzzxzzzxzzzxzzxzzxxxxxxzxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
