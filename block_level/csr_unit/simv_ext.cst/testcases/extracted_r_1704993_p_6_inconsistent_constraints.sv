class c_1704993_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704993_6;
    c_1704993_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010z1zxzx0xx1z0x0zxz11x0xz0x0x1zxzzxxzxxzxxxxzzxxzzzxxzzxzxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
