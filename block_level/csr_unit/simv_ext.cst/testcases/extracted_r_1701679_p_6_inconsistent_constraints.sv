class c_1701679_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701679_6;
    c_1701679_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zx11z000zz0x10z1xxz0xz0z10xzz01zxzxzzxxxxxxzxzxzxxzxxxzxzzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
