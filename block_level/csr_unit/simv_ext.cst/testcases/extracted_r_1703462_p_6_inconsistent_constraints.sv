class c_1703462_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703462_6;
    c_1703462_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z0z1x1zx111zxxz0z1x11x1x10xzz1zzxzzzxxxzxxxzzxxxxxxzxxzxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
