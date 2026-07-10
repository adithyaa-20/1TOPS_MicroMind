class c_1703075_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703075_6;
    c_1703075_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zz011z1z100x00x0xzx0zxz110000zzxzxxzzzxzxzzxzzxzxzxxzxzxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
