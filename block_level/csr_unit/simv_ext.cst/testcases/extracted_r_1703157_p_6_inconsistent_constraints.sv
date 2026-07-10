class c_1703157_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703157_6;
    c_1703157_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1zzxz000xxx111xzx0z0x0x10x1xzx1xxxzxzzxzxzxzzzxxzxzxzzxxzxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
