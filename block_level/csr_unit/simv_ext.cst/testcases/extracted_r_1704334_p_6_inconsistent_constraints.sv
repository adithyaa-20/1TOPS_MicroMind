class c_1704334_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704334_6;
    c_1704334_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz0z0zz1xz0z0z11x00zxz0zx0x00xzzxzzxzzzxxzxzxxxxxxzzzzxxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
