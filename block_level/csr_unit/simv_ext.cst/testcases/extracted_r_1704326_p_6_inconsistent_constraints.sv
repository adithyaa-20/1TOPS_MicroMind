class c_1704326_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704326_6;
    c_1704326_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001xxxzz0zzz1xxxzzxzz11z10x00111xzxxzzzzxzxxzxzzzxxzxxzxzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
