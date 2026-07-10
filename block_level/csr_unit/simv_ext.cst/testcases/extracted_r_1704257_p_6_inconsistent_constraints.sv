class c_1704257_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704257_6;
    c_1704257_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0000z1zx1100zz0zxzxxx1011z0xzzxxzzxzxzxzzxzxzzzxxzzzxzxxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
