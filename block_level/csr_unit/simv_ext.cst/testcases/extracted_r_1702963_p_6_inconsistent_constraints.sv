class c_1702963_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702963_6;
    c_1702963_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01x0xz1xx100zx01xzz0zxzxx1z1110zzzzzxxzzxzzzxxxxxxxzxzzxzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
