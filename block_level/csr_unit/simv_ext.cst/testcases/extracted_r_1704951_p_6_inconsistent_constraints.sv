class c_1704951_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704951_6;
    c_1704951_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz00xz01zx1zxz11111zz1100z00xz0xzzxxzzxzzxzzxzzzzzxzxzxxzxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
