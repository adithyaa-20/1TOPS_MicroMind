class c_1702383_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702383_6;
    c_1702383_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz110zx1zx1zxx0xxx0xz1z0x1zx10z0zzxxzzzxxxxxxxzxzxxzxzzxzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
