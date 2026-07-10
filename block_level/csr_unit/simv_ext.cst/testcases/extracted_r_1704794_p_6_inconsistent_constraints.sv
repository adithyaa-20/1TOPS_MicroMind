class c_1704794_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hb;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704794_6;
    c_1704794_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zx00zzz11100x1z11x101xzxzxz1xxxzxxxzxzxxxxxxxzzxxzzxzzzzxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
