class c_1703888_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703888_6;
    c_1703888_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x11xxz0x10z11x0x010x1zx0xzz0xxxzzzxzzzxzxxxzxzzxzzxzzzxzxxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
