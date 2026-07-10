class c_1703110_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703110_6;
    c_1703110_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x11z1x0xxz0x1z0z11x0z100z1xxz0zzxzzzxzzzzxxxzzzxzzzzxzxzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
