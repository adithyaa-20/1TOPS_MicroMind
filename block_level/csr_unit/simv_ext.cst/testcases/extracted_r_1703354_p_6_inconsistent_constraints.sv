class c_1703354_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703354_6;
    c_1703354_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x1z1101x0xz1x1zx0z1z0zz0x10x01zxzxxxzxxzxxzzzxxzxzzzxzzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
