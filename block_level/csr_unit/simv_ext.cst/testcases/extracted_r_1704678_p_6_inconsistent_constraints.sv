class c_1704678_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704678_6;
    c_1704678_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xz1xx111z10z0zx0zz0x1z1z10zxx00xzzxzxzxxzzxxzzzxzxxzzzzxzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
