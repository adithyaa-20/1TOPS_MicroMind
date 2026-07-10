class c_1703798_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703798_6;
    c_1703798_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxxxx1z1z101xzz1z01x1zz101xx10zxzzxzxxxxzzxzzxzxzzzzxxzzxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
