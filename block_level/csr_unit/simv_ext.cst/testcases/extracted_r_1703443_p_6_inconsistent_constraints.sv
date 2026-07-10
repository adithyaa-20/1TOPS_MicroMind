class c_1703443_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703443_6;
    c_1703443_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0z1zxx1x1z1zzzxz1x0z0zz0zzz100xzxxxxzzzzzzxzxxzzzzzzxxzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
