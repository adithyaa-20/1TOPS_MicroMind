class c_1703144_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703144_6;
    c_1703144_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00zx01xzxzz1x00xx1xxxz0x0z0xzzxxzxxzzzxzzxzzzxxxzxxxxzxxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
