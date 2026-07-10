class c_1700904_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700904_6;
    c_1700904_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxx0zxx0z0z1101z0zx10z10xx0zx11zzxxzxzxzxxxxxxzxxzzzxzxxxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
