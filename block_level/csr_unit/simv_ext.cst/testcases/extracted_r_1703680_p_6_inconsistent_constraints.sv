class c_1703680_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703680_6;
    c_1703680_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zx011z1z0zx0zzx1z0xz1x1z0xx1xzxzxzxzzzzxxzzxxxxxxzxzxzzzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
