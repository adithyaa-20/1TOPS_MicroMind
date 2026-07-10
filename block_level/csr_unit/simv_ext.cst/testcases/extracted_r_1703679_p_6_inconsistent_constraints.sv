class c_1703679_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703679_6;
    c_1703679_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzzxxzz11xxz111xz1x01xx0zx0zx00xzzxzxzzxxzxxzzxzxxzzzxzzxxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
