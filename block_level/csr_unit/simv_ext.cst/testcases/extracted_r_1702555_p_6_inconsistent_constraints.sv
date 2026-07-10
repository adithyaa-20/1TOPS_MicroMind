class c_1702555_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702555_6;
    c_1702555_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0x1x10xz1x1z0zz1z1zz0xxzx0x100zxzzxzzzzzzzzxxzxzxxzxxzxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
