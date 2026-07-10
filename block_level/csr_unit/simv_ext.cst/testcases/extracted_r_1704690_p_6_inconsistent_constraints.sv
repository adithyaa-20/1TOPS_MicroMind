class c_1704690_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704690_6;
    c_1704690_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000100xzx1x0x1z0xxxzz0xxz0000001xzxxxzzxxzxzzxxzxzxzzzxzxxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
