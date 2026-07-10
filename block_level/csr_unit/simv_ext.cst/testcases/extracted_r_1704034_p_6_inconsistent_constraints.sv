class c_1704034_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704034_6;
    c_1704034_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1zz1zx111z01zz0xz1z0zzzxxz10x1zzzxxzxzxxzxzzzzxxzzzxzzxzxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
