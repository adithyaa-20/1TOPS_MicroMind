class c_1701927_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701927_6;
    c_1701927_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01x1x11x1111zx1zx11z0x1zxz0zzxxxxxxzxzzxzzzzzxzxxzxzxzzxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
